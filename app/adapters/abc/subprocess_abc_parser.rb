# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

require "open3"
require "json"
require "rbconfig"

module Abc
  # Driven adapter implementing Music::Ports::AbcParser by running the standalone
  # ABC parser in an isolated child process with input/output caps and a hard timeout.
  class SubprocessAbcParser < Music::Ports::AbcParser
    MAX_INPUT_BYTES = 65_536
    MAX_OUTPUT_BYTES = 131_072
    DEFAULT_TIMEOUT_SECONDS = 2.0

    def initialize(
      executable: Rails.root.join("bin/abc-parse").to_s,
      timeout_seconds: DEFAULT_TIMEOUT_SECONDS,
      max_input_bytes: MAX_INPUT_BYTES
    )
      @executable = executable
      @timeout_seconds = timeout_seconds
      @max_input_bytes = max_input_bytes
    end

    def parse(raw_abc)
      unless raw_abc.is_a?(String)
        return ParseResult.failure(error_code: :invalid_input, error_message: "ABC Notation must be text.")
      end

      if raw_abc.bytesize == 0
        return ParseResult.failure(error_code: :empty_input, error_message: "ABC Notation is empty.")
      end

      if raw_abc.bytesize > @max_input_bytes
        return ParseResult.failure(error_code: :input_too_large, error_message: "ABC Notation exceeds maximum allowed size.")
      end

      if raw_abc.include?("\0") || !raw_abc.valid_encoding?
        return ParseResult.failure(error_code: :invalid_encoding, error_message: "ABC Notation contains invalid characters.")
      end

      stdout_data, timed_out, status = run_subprocess(raw_abc)

      if timed_out
        return ParseResult.failure(error_code: :parse_timeout, error_message: "ABC Notation could not be parsed (timed out).")
      end

      unless status&.success?
        return ParseResult.failure(error_code: :parse_error, error_message: "ABC Notation could not be parsed.")
      end

      decode_result(stdout_data)
    end

    private

    def run_subprocess(raw_abc)
      stdout_buf = +""
      timed_out = false
      status = nil

      Open3.popen3(RbConfig.ruby, @executable, pgroup: true) do |stdin, stdout, stderr, wait_thr|
        stdin.binmode
        stdout.binmode
        stderr.binmode

        begin
          stdin.write(raw_abc)
        rescue Errno::EPIPE
          # Child exited early
        ensure
          stdin.close
        end

        deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + @timeout_seconds
        readers = [ stdout, stderr ]

        until readers.empty?
          remaining = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
          if remaining <= 0
            timed_out = true
            kill_process_group(wait_thr.pid)
            break
          end

          ready, = IO.select(readers, nil, nil, remaining)
          if ready.nil?
            timed_out = true
            kill_process_group(wait_thr.pid)
            break
          end

          ready.each do |io|
            chunk = io.read_nonblock(8192)
            if io == stdout
              stdout_buf << chunk
              if stdout_buf.bytesize > MAX_OUTPUT_BYTES
                timed_out = true
                kill_process_group(wait_thr.pid)
                readers.clear
                break
              end
            end
          rescue EOFError, Errno::EIO
            readers.delete(io)
          rescue IO::WaitReadable
            next
          end
        end

        status = wait_thr.value
      end

      [ stdout_buf, timed_out, status ]
    end

    def kill_process_group(pid)
      Process.kill("KILL", -pid)
    rescue Errno::ESRCH, Errno::EPERM
      Process.kill("KILL", pid) rescue nil
    end

    def decode_result(stdout_data)
      parsed = JSON.parse(stdout_data, symbolize_names: true)
      if parsed[:ok] && parsed[:attributes].is_a?(Hash)
        ParseResult.success(attributes: parsed[:attributes])
      else
        ParseResult.failure(
          error_code: (parsed[:error_code] || "parse_error").to_sym,
          error_message: parsed[:error_message] || "ABC Notation could not be parsed."
        )
      end
    rescue JSON::ParserError
      ParseResult.failure(error_code: :parse_error, error_message: "ABC Notation could not be parsed.")
    end
  end
end
