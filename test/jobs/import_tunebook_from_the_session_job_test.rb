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

require "test_helper"

class ImportTunebookFromTheSessionJobTest < ActiveJob::TestCase
  test "enqueues and performs background Tunebook import for a Musician" do
    musician = Web::Container.musician_repository.save(
      Authentication::Musician.new(username: "jobber", credentials: "digest")
    )
    Music::TunebookHoldings.new(tunebook_repository: Web::Container.tunebook_repository).provision_for(musician)
    Web::Container.the_session_cache_store.upsert_tune(
      tune_id: 10935,
      name: "The Kesh Jig",
      tune_type: "jig",
      settings: [
        {
          setting_id: 109350,
          key: "Gmaj",
          meter: "6/8",
          abc: "|:G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3:|"
        }
      ]
    )

    assert_enqueued_with(job: ImportTunebookFromTheSessionJob) do
      ImportTunebookFromTheSessionJob.perform_later(
        musician_id: musician.id,
        member_id: 56194,
        tune_ids: [ 10935 ]
      )
    end

    perform_enqueued_jobs

    reloaded = Web::Container.musician_repository.find_by_id(musician.id)
    assert_equal [ "The Kesh Jig" ], Web::Container.tunebook_repository.owned_by(reloaded).tunes.map(&:title)
  end
end
