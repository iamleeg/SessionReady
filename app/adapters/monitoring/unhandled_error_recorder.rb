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

module Monitoring
  # Subscribed to Rails.error. Records each Error once, at the edge of the system, in the ErrorLog.
  #   post: error.handled implies the ErrorLog is unchanged (UC18 R1)
  #   post: not error.handled implies the ErrorLog has a new report at occurredAt, with the error's origin
  #         (unattributed if it has none) and step
  # Rails reports an exception as handled when the application rescued it, and does not report the ones
  # it turns into a client-error response (such as a 404 for an unknown URL). Recording must never fail
  # the request or job that raised the Error, so a failure to record is only logged.
  class UnhandledErrorRecorder
    SUMMARY_LENGTH = 200
    DESCRIPTION_LENGTH = 4_000
    BACKTRACE_LINES = 60
    REDACTED = "[FILTERED]"
    WITHHELD = "message withheld: the request included credentials"
    # A stored credential digest, such as Authentication::Musician#credentials (UC18 R7).
    CREDENTIAL_DIGEST = %r{\$2[abxy]?\$\d{2}\$[./A-Za-z0-9]{53}}

    def self.default
      new(error_log: Web::Container.error_log)
    end

    def initialize(error_log:, clock: -> { Time.current }, logger: Rails.logger)
      @error_log = error_log
      @clock = clock
      @logger = logger
    end

    def report(error, handled:, severity: nil, context: {}, source: nil)
      return if handled

      origin = ErrorAttribution.origin_of(error) || Administration::ErrorOrigin::UNATTRIBUTED
      step = ErrorAttribution.step_of(error)
      notes = []
      if step.nil? && origin != Administration::ErrorOrigin::UNATTRIBUTED
        # A context ran outside every use-case step (for example from the console), so the Error cannot
        # be placed at a step (R9); it is recorded as Unattributed (R10), noting the context's use case.
        notes << "Raised in #{Administration::ErrorOrigin.use_case(origin)} outside any use-case step."
        origin = Administration::ErrorOrigin::UNATTRIBUTED
      end

      # UC18 R7: when the request included credentials, nothing the error says is recorded, because it
      # may repeat what the Musician typed; the class names and backtraces (files and lines) are enough.
      withhold = ErrorAttribution.carries_credentials?(error)
      @error_log.record(
        origin:,
        step:,
        occurred_at: @clock.call,
        summary: redact(summary(error, withhold:)),
        description: withhold ? "Withheld, because the request included credentials (UC18 R7)." : redact(error.message.to_s.truncate(DESCRIPTION_LENGTH)),
        technical_detail: redact((notes + technical_detail(error, source, withhold:)).join("\n"))
      )
    rescue StandardError => recording_error
      @logger.error(
        "[UnhandledErrorRecorder] could not record #{error.class}: #{recording_error.class}: #{recording_error.message}"
      )
      nil
    end

    private

    def summary(error, withhold:)
      "#{error.class.name}#{headline(error, withhold:)}".truncate(SUMMARY_LENGTH)
    end

    def headline(error, withhold:)
      return " (#{WITHHELD})" if withhold

      first_line = error.message.to_s.lines.first.to_s.strip
      first_line.empty? ? "" : ": #{first_line}"
    end

    def technical_detail(error, source, withhold:)
      lines = []
      lines << "Reported by: #{source}" if source
      ErrorAttribution.causes(error).each_with_index do |e, index|
        lines << "" << "Caused by: #{e.class.name}#{headline(e, withhold:)}" if index.positive?
        lines.concat(Array(e.backtrace).first(BACKTRACE_LINES))
      end
      lines
    end

    # A stored credential digest may still turn up in the message of an Error in any request.
    def redact(text)
      text.gsub(CREDENTIAL_DIGEST, REDACTED)
    end
  end
end
