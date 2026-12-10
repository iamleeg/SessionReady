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
  module Ports
    class TheSessionCatalog
      SettingEntry = Data.define(:setting_id, :key, :meter, :abc)
      TuneEntry = Data.define(:tune_id, :name, :tune_type, :settings)

      CatalogResult = Data.define(:success, :tune_entry, :error_code, :error_message) do
        def success?
          success
        end

        def self.success(tune_entry:)
          new(success: true, tune_entry: tune_entry, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, tune_entry: nil, error_code: error_code, error_message: error_message)
        end
      end

      TunebookResult = Data.define(:success, :member_id, :tune_ids, :error_code, :error_message) do
        def success?
          success
        end

        def self.success(member_id:, tune_ids:)
          new(success: true, member_id: member_id, tune_ids: tune_ids, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, member_id: nil, tune_ids: [], error_code: error_code, error_message: error_message)
        end
      end

      def fetch_tune(tune_id)
        raise NotImplementedError
      end

      def fetch_member_tunebook(member_id)
        raise NotImplementedError
      end
    end
  end
end
