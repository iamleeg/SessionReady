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
  # Weaves the ErrorAttributionAspect's advice into its join points (see the UC18 design).
  #
  # Pointcut contextOperations: every public operation of a context class that declares the use case
  # it realizes («useCaseRealization»), as USE_CASE = "UCnn". The contexts know nothing of this:
  # config/initializers/error_reporting.rb weaves each one as Zeitwerk loads it.
  #
  # Pointcut interactionSteps: operations declared with use_case_step («useCaseStep») in a controller,
  # job or gateway; see UseCaseSteps.
  module ErrorAttributionAspect
    WOVEN = :@__session_ready_error_attribution_woven

    module_function

    def context_join_point?(constant_path, value)
      value.is_a?(Class) && constant_path.match?(/::Contexts::/) && value.const_defined?(:USE_CASE, false)
    end

    def weave_context(context_class)
      return if context_class.instance_variable_defined?(WOVEN)

      origin = Administration::ErrorOrigin.for_use_case(context_class::USE_CASE)
      context_class.prepend(advice_module("AttributeToUseCase", context_class.public_instance_methods(false)) do |error|
        ErrorAttribution.attribute_to_use_case(error, origin)
      end)
      context_class.instance_variable_set(WOVEN, true)
    end

    def weave_step(target_class, operation, step)
      target_class.prepend(advice_module("AttributeToStep", [ operation ]) do |error|
        ErrorAttribution.attribute_to_step(error, step)
      end)
    end

    # afterThrowing advice: the operation runs unchanged, and an exception escaping it is tagged and re-raised.
    def advice_module(name, operations, &advice)
      Module.new do
        operations.each do |operation|
          define_method(operation) do |*args, **kwargs, &block|
            super(*args, **kwargs, &block)
          rescue Exception => error # rubocop:disable Lint/RescueException -- re-raised unchanged
            advice.call(error)
            raise
          end
        end

        define_singleton_method(:inspect) { "Monitoring::ErrorAttributionAspect::#{name}(#{operations.join(", ")})" }
      end
    end
  end
end
