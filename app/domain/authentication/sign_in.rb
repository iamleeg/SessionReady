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
  class SignIn
    attr_reader :id, :musician

    def initialize(musician:, id: nil)
      @id = id
      @musician = musician
      check_invariants!
    end

    private

    # OCL invariant from SessionReady model (Authentication::SignIn):
    # - inv: not self.musician.oclIsUndefined()
    def check_invariants!
      unless musician.is_a?(Authentication::Musician)
        raise ContractError, "Invariant violated: SignIn must be associated with an Authentication::Musician"
      end
    end
  end
end
