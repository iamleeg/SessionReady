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
  # The model's RaisedError: an exception, tagged by the advices as it escapes join points with the
  # use case it is counted against (origin) and the use-case step at which it happened.
  # An existing tag always wins, so the innermost join point decides (UC18 R2, R9).
  module ErrorAttribution
    ORIGIN = :@__session_ready_error_origin
    STEP = :@__session_ready_use_case_step
    CARRIES_CREDENTIALS = :@__session_ready_carries_credentials

    module_function

    # Advice attributeToUseCase, at the operations of a «useCaseRealization» context.
    #   post: error.origin = (if error.origin@pre.oclIsUndefined() then joinPointUseCase else error.origin@pre endif)
    def attribute_to_use_case(error, origin)
      tag(error, ORIGIN, origin)
    end

    # Advice attributeToStep, at a «useCaseStep» operation.
    #   post: error.step = (if error.step@pre.oclIsUndefined() then joinPointStep else error.step@pre endif)
    #   post: error.origin = (if error.origin@pre.oclIsUndefined() then joinPointStep.useCase else error.origin@pre endif)
    def attribute_to_step(error, step)
      tag(error, STEP, step)
      tag(error, ORIGIN, step.use_case)
    end

    # The error happened while handling input that included credentials, so nothing it says may be
    # recorded (UC18 R7). Only the fact is kept: never the input itself.
    def mark_carries_credentials(error)
      tag(error, CARRIES_CREDENTIALS, true)
    end

    def origin_of(error)
      find_tag(error, ORIGIN)
    end

    def step_of(error)
      find_tag(error, STEP)
    end

    def carries_credentials?(error)
      causes(error).any? { |e| e.instance_variable_get(CARRIES_CREDENTIALS) }
    end

    def tag(error, name, value)
      return if error.frozen? || error.instance_variable_defined?(name)

      error.instance_variable_set(name, value)
    end

    # An exception raised while handling another carries the first one as its cause; if the new one
    # escaped no join point of its own, it is attributed like the one that caused it.
    def find_tag(error, name)
      causes(error).each do |e|
        return e.instance_variable_get(name) if e.instance_variable_defined?(name)
      end
      nil
    end

    def causes(error)
      chain = []
      while error && !chain.include?(error)
        chain << error
        error = error.cause
      end
      chain
    end
  end
end
