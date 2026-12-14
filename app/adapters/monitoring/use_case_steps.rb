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
  # «useCaseStep»: marks the operations at which the system knows which use-case step it is carrying
  # out (UC18 R9), so that an Error escaping one is reported at that step.
  module UseCaseSteps
    def self.step(use_case, number)
      Administration::UseCaseStep.new(use_case: Administration::ErrorOrigin.for_use_case(use_case), number:)
    end

    # For controllers: each action is a Musician's request at one step of a use case.
    #   use_case_step "UC03", 3, only: :create
    #   use_case_step("UC08", only: :show) { params[:scope] == "full" ? 3 : 1 }   # the step depends on the request
    # An exception escaping a request that included a credentials field is marked as carrying
    # credentials, so that nothing it says is recorded (UC18 R7).
    module Controller
      extend ActiveSupport::Concern

      # The credentials fields of UC01, UC02 and UC14: password, password_confirmation, current_password,
      # new_password and new_password_confirmation.
      CREDENTIALS_FIELD = /passw/i

      included do
        class_attribute :use_case_steps, instance_writer: false, default: {}
        around_action :attribute_errors_to_use_case_step
      end

      class_methods do
        def use_case_step(use_case, number = nil, only:, &number_for_request)
          raise ArgumentError, "Give a step number or a block, not both" if number && number_for_request

          use_case_steps = self.use_case_steps.dup
          Array(only).each do |action|
            use_case_steps[action.to_s] = { use_case:, number:, number_for_request: }
          end
          self.use_case_steps = use_case_steps.freeze
        end
      end

      private

      def attribute_errors_to_use_case_step
        yield
      rescue Exception => error # rubocop:disable Lint/RescueException -- re-raised unchanged
        ErrorAttribution.mark_carries_credentials(error) if credentials_in_request?
        if (step = current_use_case_step)
          ErrorAttribution.attribute_to_step(error, step)
        end
        raise
      end

      def current_use_case_step
        declaration = use_case_steps[action_name]
        return nil unless declaration

        number = declaration[:number] || instance_exec(&declaration[:number_for_request])
        UseCaseSteps.step(declaration[:use_case], number)
      end

      def credentials_in_request?(parameters = request.parameters)
        parameters.any? do |key, value|
          key.to_s.match?(CREDENTIALS_FIELD) || (value.is_a?(Hash) && credentials_in_request?(value))
        end
      end
    end

    # For jobs: performing the job is background work at one step of a use case.
    #   use_case_step "UC04", 5
    module Job
      extend ActiveSupport::Concern

      class_methods do
        def use_case_step(use_case, number)
          step = UseCaseSteps.step(use_case, number)
          around_perform do |_job, perform|
            perform.call
          rescue Exception => error # rubocop:disable Lint/RescueException -- re-raised unchanged
            ErrorAttribution.attribute_to_step(error, step)
            raise
          end
        end
      end
    end

    # For gateways: each operation is one exchange with another system, at one step of a use case.
    #   use_case_step "UC13", 3, on: :fetch_tune
    module Operations
      def use_case_step(use_case, number, on:)
        ErrorAttributionAspect.weave_step(self, on, UseCaseSteps.step(use_case, number))
      end
    end
  end
end
