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

# UC18: how use cases, steps and times appear in the Administration UI.
module ErrorReportsHelper
  USE_CASE_TITLES = {
    "UC01" => "Register",
    "UC02" => "Log In",
    "UC03" => "Add Tune to Tunebook",
    "UC04" => "Import Tunebook from thesession.org",
    "UC05" => "View Suggested Tune",
    "UC06" => "Record Practice",
    "UC07" => "Skip Suggested Tune",
    "UC08" => "Disclose Dots",
    "UC09" => "View Tunebook",
    "UC10" => "Update Tune",
    "UC11" => "Remove Tune",
    "UC12" => "Delete Account",
    "UC13" => "Import Tune from thesession.org",
    "UC14" => "Update Credentials",
    "UC15" => "Log Out",
    "UC16" => "Change Shortcut Preference",
    "UC17" => "View Musician Count",
    "UC18" => "View Error Reports",
    "UC19" => "View thesession.org Cache Performance"
  }.freeze
  UNATTRIBUTED_PARAM = "Unattributed"

  # "UC09", or "Unattributed": how an origin appears in the UI and its URLs.
  def origin_param(origin)
    Administration::ErrorOrigin.use_case(origin) || UNATTRIBUTED_PARAM
  end

  def origin_from_param(param)
    return Administration::ErrorOrigin::UNATTRIBUTED if param == UNATTRIBUTED_PARAM
    return nil unless param.to_s.match?(/\AUC\d{2}\z/)

    Administration::ErrorOrigin.for_use_case(param)
  rescue Administration::ContractError
    nil
  end

  def origin_title(origin)
    use_case = Administration::ErrorOrigin.use_case(origin)
    use_case ? "#{use_case} — #{USE_CASE_TITLES.fetch(use_case)}" : UNATTRIBUTED_PARAM
  end

  def error_time(time)
    time&.utc&.strftime("%Y-%m-%d %H:%M UTC")
  end

  def error_week(time)
    time.utc.strftime("%Y-%m-%d")
  end
end
