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

class ImportTunebookFromTheSessionJob < ApplicationJob
  queue_as :default

  # «useCaseStep»: the background import the Musician starts in UC04 step 5 (UC18 R3, R9).
  use_case_step "UC04", 5

  def perform(musician_id:, member_id:, tune_ids: nil)
    musician = Web::Container.musician_repository.find_by_id(musician_id)
    return unless musician

    Web::Container.new.import_tunebook_from_the_session.import_for_musician(
      musician: musician,
      member_id: member_id,
      tune_ids: tune_ids
    )
  end
end
