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
require "support/owned_tunebooks"

module Practising
  class SuggestionTest < ActiveSupport::TestCase
    setup do
      @tune_in_tunebook = Music::Tune.new(id: 1, title: "The Kesh Jig")
      @other_tune = Music::Tune.new(id: 2, title: "Cooley's")
      @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
      @tunebook = Music::Tunebook.new(id: 10, owner_id: @musician.id, tunes: [ @tune_in_tunebook ])
      @sign_in = Authentication::SignIn.new(id: 100, musician: @musician)
    end

    test "constructs a valid Suggestion for a Tune in the signed-in Musician's Tunebook" do
      suggestion = Practising::Suggestion.new(sign_in: @sign_in, tune: @tune_in_tunebook, tunebook: @tunebook)

      assert_equal @sign_in, suggestion.sign_in
      assert_equal @tune_in_tunebook, suggestion.tune
    end

    test "enforces OCL invariant: the signed-in Musician's own Tunebook includes the Tune" do
      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: @sign_in, tune: @other_tune, tunebook: @tunebook)
      end
    end

    test "the Tunebook must be the signed-in Musician's own" do
      someone_elses = Music::Tunebook.new(id: 11, owner_id: 2, tunes: [ @tune_in_tunebook ])

      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: @sign_in, tune: @tune_in_tunebook, tunebook: someone_elses)
      end
    end

    test "enforces type invariants on sign_in and tune" do
      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: nil, tune: @tune_in_tunebook, tunebook: @tunebook)
      end

      assert_raises(Practising::ContractError) do
        Practising::Suggestion.new(sign_in: @sign_in, tune: nil, tunebook: @tunebook)
      end
    end

    test "offers controls to record practice, with or without a Confidence" do
      assert_equal %w[record_practice record_confidence], suggest.on_screen_controls
    end

    test "offers a control to disclose Dots only if the Tune has any" do
      assert_includes suggest(dots: "G3 GAB|").on_screen_controls, "disclose_dots"
      assert_not_includes suggest(dots: "").on_screen_controls, "disclose_dots"
    end

    test "offers a control to skip only if there's another Tune to suggest" do
      assert_includes suggest(others: [ @other_tune ]).on_screen_controls, "skip"
    end

    test "has a Shortcut for every on-screen control when Shortcuts are enabled" do
      suggestion = suggest(dots: "G3 GAB|", others: [ @other_tune ])

      assert_equal 4, suggestion.shortcuts.size
      assert_equal suggestion.on_screen_controls, suggestion.shortcuts
    end

    test "has no Shortcuts, but the same on-screen controls, when Shortcuts are disabled" do
      enabled = suggest(dots: "G3 GAB|", others: [ @other_tune ])
      disabled = suggest(dots: "G3 GAB|", others: [ @other_tune ], shortcuts_enabled: false)

      assert_empty disabled.shortcuts
      assert_equal enabled.on_screen_controls, disabled.on_screen_controls
    end

    private

    def suggest(dots: nil, others: [], shortcuts_enabled: true)
      tune = Music::Tune.new(id: 1, title: "The Kesh Jig", dots: dots)
      musician = Authentication::Musician.new(
        id: 1, username: "fiddler", credentials: "hash", shortcuts_enabled: shortcuts_enabled
      )
      tunebook = Music::Tunebook.new(id: 10, owner_id: musician.id, tunes: [ tune, *others ])
      Practising::Suggestion.new(sign_in: Authentication::SignIn.new(id: 100, musician: musician), tune:, tunebook:)
    end
  end
end
