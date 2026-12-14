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
  module Contexts
    # DCI Context for UC16 — Change Shortcut Preference.
    # Binds the signed-in Musician Data object to the ShortcutPreferenceHolder Role.
    class ChangeShortcutPreferenceContext
      # «useCaseRealization»: Errors escaping this context are counted against UC16 (UC18 R2).
      USE_CASE = "UC16"

      Result = Data.define(:status, :musician) do
        def success?
          status == :success
        end

        def self.success(musician:)
          new(status: :success, musician: musician)
        end
      end

      def initialize(sign_in_repository:, musician_repository:)
        @sign_in_repository = sign_in_repository
        @musician_repository = musician_repository
      end

      def call(enabled:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        unless [ true, false ].include?(enabled)
          raise ContractError, "Precondition violated: enabled must be a Boolean"
        end

        shortcut_preference_holder = Authentication::Roles::ShortcutPreferenceHolder.new(
          current_sign_in.musician,
          musician_repository: @musician_repository
        )

        Result.success(musician: shortcut_preference_holder.change_shortcut_preference(enabled))
      end
    end
  end
end
