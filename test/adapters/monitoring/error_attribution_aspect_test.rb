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

require "test_helper"

module Monitoring
  # The ErrorAttributionAspect's advice (UC18 R2, R9), woven into stand-in join points.
  class ErrorAttributionAspectTest < ActiveSupport::TestCase
    UC03 = "uc03_add_tune_to_tunebook"
    UC13 = "uc13_import_tune_from_thesession_org"

    class Boom < StandardError; end

    def context_class(use_case, &body)
      Class.new do
        const_set(:USE_CASE, use_case)
        class_eval(&body)
        ErrorAttributionAspect.weave_context(self)
      end
    end

    def step(use_case, number)
      Administration::UseCaseStep.new(use_case: Administration::ErrorOrigin.for_use_case(use_case), number:)
    end

    test "an exception escaping a context is tagged with its use case and re-raised unchanged" do
      context = context_class("UC13") { def call(url:) = raise(Boom, "failed for #{url}") }

      error = assert_raises(Boom) { context.new.call(url: "https://thesession.org/tunes/1") }

      assert_equal "failed for https://thesession.org/tunes/1", error.message
      assert_equal UC13, ErrorAttribution.origin_of(error)
      assert_nil ErrorAttribution.step_of(error)
    end

    test "a context's operations behave as before when nothing goes wrong" do
      context = context_class("UC13") { def call(a, b: 1, &block) = block.call(a + b) }

      assert_equal 6, context.new.call(2, b: 3) { |x| x + 1 }
    end

    test "only public operations are join points, and weaving twice wraps once" do
      context = context_class("UC13") do
        def call = helper
        private def helper = raise(Boom)
      end
      ErrorAttributionAspect.weave_context(context)

      assert_equal 1, context.ancestors.count { |m| m.inspect.include?("AttributeToUseCase") }
      assert_not context.new.respond_to?(:helper)
    end

    test "the innermost context decides the use case: an included use case is blamed, not its includer (R2)" do
      included = context_class("UC13") { def call = raise(Boom) }
      including = context_class("UC03") { define_method(:call) { included.new.call } }

      error = assert_raises(Boom) { including.new.call }

      assert_equal UC13, ErrorAttribution.origin_of(error)
    end

    test "a step join point records the step, and the use case if no context has (R9)" do
      gateway = Class.new do
        extend UseCaseSteps::Operations
        def fetch_tune(_id) = raise(Boom)
        use_case_step "UC13", 3, on: :fetch_tune
      end

      error = assert_raises(Boom) { gateway.new.fetch_tune(1) }

      assert_equal step("UC13", 3), ErrorAttribution.step_of(error)
      assert_equal UC13, ErrorAttribution.origin_of(error)
    end

    test "the step of an including use case's request does not change the included use case's blame" do
      included = context_class("UC13") { def call = raise(Boom) }

      error = assert_raises(Boom) do
        included.new.call
      rescue Boom => e
        ErrorAttribution.attribute_to_step(e, step("UC03", 3)) # as the controller's advice would
        raise
      end

      assert_equal UC13, ErrorAttribution.origin_of(error)
      assert_equal step("UC03", 3), ErrorAttribution.step_of(error)
    end

    test "an exception raised while handling a tagged one is attributed like its cause" do
      context = context_class("UC13") { def call = raise(Boom) }

      error = assert_raises(RuntimeError) do
        context.new.call
      rescue Boom
        raise "could not recover"
      end

      assert_equal UC13, ErrorAttribution.origin_of(error)
    end

    test "every context that realizes a use case is woven as it loads, and declares a use case of the model" do
      Rails.autoloaders.main.eager_load_dir(Rails.root.join("app/domain"))
      contexts = [ Authentication, Music, Practising, Administration ].flat_map do |package|
        package::Contexts.constants.map { |name| package::Contexts.const_get(name) }.grep(Class)
      end.reject { |c| c < ActiveSupport::TestCase }

      realizing, others = contexts.partition { |c| c.const_defined?(:USE_CASE, false) }
      assert_equal [ "Authentication::Contexts::UpdateProfilePreferencesContext" ], others.map(&:name),
        "Only the dots display preference has no use case of its own"
      realizing.each do |context|
        assert context.instance_variable_defined?(ErrorAttributionAspect::WOVEN), "#{context} was not woven"
        assert Administration::ErrorOrigin.for_use_case(context::USE_CASE)
      end
      assert_equal 19, realizing.map { |c| c::USE_CASE }.uniq.size
    end

    test "a real context tags an Error that escapes it" do
      context = Music::Contexts::ViewTunebookContext.new(
        sign_in_repository: Object.new.tap { |r| def r.current = raise(Boom) },
        tunebook_repository: nil
      )

      error = assert_raises(Boom) { context.call(sort_by: "title", direction: "asc", page: 1) }

      assert_equal "uc09_view_tunebook", ErrorAttribution.origin_of(error)
    end
  end
end
