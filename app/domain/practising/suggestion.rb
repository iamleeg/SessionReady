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

module Practising
  class Suggestion
    # tunebook: the Musician's own Tunebook, Music::Tunebook.allInstances()->any(t | t.owner = signIn.musician).
    attr_reader :sign_in, :tune, :tunebook

    def initialize(sign_in:, tune:, tunebook:)
      @sign_in = sign_in
      @tune = tune
      @tunebook = tunebook
      check_invariants!
    end

    # What the Musician can do with this Suggestion, whatever their preferences.
    def on_screen_controls
      controls = [ SuggestionAction::RECORD_PRACTICE, SuggestionAction::RECORD_CONFIDENCE ]
      controls << SuggestionAction::DISCLOSE_DOTS if tune.dots.present?
      controls << SuggestionAction::SKIP if tunebook.tunes.size > 1
      controls
    end

    # The actions that respond to a Shortcut. OCL from SessionReady model (Practising::Suggestion):
    # - body: if self.signIn.musician.shortcutsEnabled then self.onScreenControls() else Set{} endif
    def shortcuts
      sign_in.musician.shortcuts_enabled? ? on_screen_controls : []
    end

    private

    # OCL invariant from SessionReady model (Practising::Suggestion):
    # - inv: Music::Tunebook.allInstances()->any(t | t.owner = self.signIn.musician).tunes->includes(self.tune)
    def check_invariants!
      unless sign_in.is_a?(Authentication::SignIn)
        raise ContractError, "Invariant violated: Suggestion must reference an Authentication::SignIn"
      end

      unless tune.is_a?(Music::Tune)
        raise ContractError, "Invariant violated: Suggestion must reference a Music::Tune"
      end

      unless tunebook.is_a?(Music::Tunebook) && tunebook.owner_id == sign_in.musician.id
        raise ContractError, "Invariant violated: Suggestion.tunebook is the signed-in Musician's own Tunebook"
      end

      tunebook_tunes = tunebook.tunes
      included = tunebook_tunes.any? { |t| (!t.id.nil? && t.id == tune.id) || t.title == tune.title }
      unless included
        raise ContractError, "Invariant violated: the Musician's Tunebook includes self.tune"
      end
    end
  end
end
