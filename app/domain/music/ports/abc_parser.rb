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
    class AbcParser
      ParseResult = Data.define(:success, :attributes, :error_code, :error_message) do
        def success?
          success
        end

        def self.success(attributes:)
          new(success: true, attributes: attributes, error_code: nil, error_message: nil)
        end

        def self.failure(error_code:, error_message:)
          new(success: false, attributes: nil, error_code: error_code, error_message: error_message)
        end
      end

      def parse(raw_abc)
        raise NotImplementedError
      end
    end
  end
end
