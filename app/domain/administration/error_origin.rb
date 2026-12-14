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

module Administration
  # The use case an Error is counted against (UC18 R2), or none (R10). Mirrors the ErrorOrigin
  # enumeration in the model; each value begins with the use case's number, as in "uc13_...".
  module ErrorOrigin
    UNATTRIBUTED = "unattributed"

    VALUES = %w[
      uc01_register
      uc02_log_in
      uc03_add_tune_to_tunebook
      uc04_import_tunebook_from_thesession_org
      uc05_view_suggested_tune
      uc06_record_practice
      uc07_skip_suggested_tune
      uc08_disclose_dots
      uc09_view_tunebook
      uc10_update_tune
      uc11_remove_tune
      uc12_delete_account
      uc13_import_tune_from_thesession_org
      uc14_update_credentials
      uc15_log_out
      uc16_change_shortcut_preference
      uc17_view_musician_count
      uc18_view_error_reports
      uc19_view_thesession_cache_performance
      unattributed
    ].freeze

    def self.valid?(value)
      VALUES.include?(value)
    end

    # The origin of the use case numbered like "UC13".
    def self.for_use_case(use_case)
      prefix = "#{use_case.to_s.downcase}_"
      VALUES.find { |value| value.start_with?(prefix) } or
        raise ContractError, "No ErrorOrigin for use case #{use_case.inspect}"
    end

    # "UC13" for "uc13_import_tune_from_thesession_org"; nil for unattributed.
    def self.use_case(origin)
      return nil if origin == UNATTRIBUTED

      origin.split("_", 2).first.upcase
    end
  end
end
