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

module Authentication
  class Musician
    attr_reader :id, :username, :credentials, :tunebook, :dots_display_mode

    # administrator is read-only within SessionReady: it is decided outside the app (README: Administrator).
    def initialize(username:, credentials:, tunebook: Music::Tunebook.new, dots_display_mode: DotsDisplayMode::DEFAULT, shortcuts_enabled: true, administrator: false, id: nil)
      @id = id
      @username = username
      @credentials = credentials
      @tunebook = tunebook
      @dots_display_mode = dots_display_mode
      @shortcuts_enabled = shortcuts_enabled
      @administrator = administrator
      check_invariants!
    end

    def with_credentials(new_credentials)
      self.class.new(
        id: id,
        username: username,
        credentials: new_credentials,
        tunebook: tunebook,
        dots_display_mode: dots_display_mode,
        shortcuts_enabled: shortcuts_enabled?,
        administrator: administrator?
      )
    end

    def shortcuts_enabled?
      @shortcuts_enabled
    end

    def administrator?
      @administrator
    end

    private

    # OCL invariants from SessionReady model (Authentication::Musician):
    # - inv: self.username.size() > 0
    # - inv: self.credentials.size() > 0
    # - structural 1..1 composition with Music::Tunebook
    def check_invariants!
      unless username.is_a?(String) && username.strip.size > 0
        raise ContractError, "Invariant violated: Musician.username.size() > 0"
      end

      unless credentials.is_a?(String) && credentials.size > 0
        raise ContractError, "Invariant violated: Musician.credentials.size() > 0"
      end

      unless tunebook.is_a?(Music::Tunebook)
        raise ContractError, "Invariant violated: Musician must own a Music::Tunebook"
      end

      unless DotsDisplayMode.valid?(dots_display_mode)
        raise ContractError, "Invariant violated: Musician.dotsDisplayMode must be a valid DotsDisplayMode"
      end

      unless [ true, false ].include?(shortcuts_enabled?)
        raise ContractError, "Invariant violated: Musician.shortcutsEnabled must be a Boolean"
      end

      unless [ true, false ].include?(administrator?)
        raise ContractError, "Invariant violated: Musician.isAdministrator must be a Boolean"
      end
    end
  end
end
