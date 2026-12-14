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

module Music
  module Contexts
    # DCI Context for UC11 — Remove Tune.
    # Binds the signed-in Musician's Tunebook to the TunebookCollection role.
    class RemoveTuneFromTunebookContext
      # «useCaseRealization»: Errors escaping this context are counted against UC11 (UC18 R2).
      USE_CASE = "UC11"

      Result = Data.define(:status, :removed_tune) do
        def success?
          status == :success
        end

        def self.success(removed_tune:)
          new(status: :success, removed_tune: removed_tune)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
      end

      # Enforces UC11 OCL preconditions:
      # - pre: Authentication::SignIn.allInstances()->exists(s | s.musician.tunebook.tunes->notEmpty())
      # - pre: Tunebook contains the Tune to be removed
      def call(tune_id:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        tunebook = @tunebook_repository.owned_by(current_sign_in.musician)
        tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless tune
          raise ContractError, "Precondition violated: Tunebook must contain the Tune to be removed"
        end

        collection = Music::Roles::TunebookCollection.new(
          tunebook,
          tunebook_repository: @tunebook_repository
        )
        removed = collection.remove_tune(tune)
        Result.success(removed_tune: removed)
      end
    end
  end
end
