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
require "support/failure_injection"

# UC18: Errors in background work and in exchanges with thesession.org are placed at their use-case
# steps (R3, R9), and old Error Reports are pruned (R6).
class ErrorReportingJobsTest < ActiveJob::TestCase
  include FailureInjection

  class Boom < StandardError; end

  test "an Error in the background import is at UC04 step 5, counted against the use case that failed" do
    musician = Web::Container.musician_repository.save(
      Authentication::Musician.new(username: "jobber", credentials: "digest")
    )
    Music::TunebookHoldings.new(tunebook_repository: Web::Container.tunebook_repository).provision_for(musician)

    error = failing(Web::Container.the_session_cache_store, :find_tune, Boom.new("cache unreadable")) do
      assert_raises(Boom) do
        ImportTunebookFromTheSessionJob.perform_now(musician_id: musician.id, member_id: 1, tune_ids: [ 10935 ])
      end
    end

    # The Tune fetch is the innermost step: UC13 (included for each Tune) at its step 3.
    assert_equal "uc13_import_tune_from_thesession_org", Monitoring::ErrorAttribution.origin_of(error)
    assert_equal Monitoring::UseCaseSteps.step("UC13", 3), Monitoring::ErrorAttribution.step_of(error)
  end

  test "an Error in the background import outside a thesession.org exchange is at UC04 step 5" do
    failing(Web::Container.musician_repository, :find_by_id, Boom.new("no database")) do
      error = assert_raises(Boom) do
        ImportTunebookFromTheSessionJob.perform_now(musician_id: 1, member_id: 1)
      end

      assert_equal "uc04_import_tunebook_from_thesession_org", Monitoring::ErrorAttribution.origin_of(error)
      assert_equal Monitoring::UseCaseSteps.step("UC04", 5), Monitoring::ErrorAttribution.step_of(error)
    end
  end

  test "an Error fetching the member's Tunebook list is at UC04 step 4" do
    http = Object.new.tap { |h| def h.fetch_member_tunebook(_id) = raise(Boom) }
    catalog = TheSession::CachedCatalog.new(cache_store: Web::Container.the_session_cache_store, http_client: http)

    error = assert_raises(Boom) { catalog.fetch_member_tunebook(1) }

    assert_equal Monitoring::UseCaseSteps.step("UC04", 4), Monitoring::ErrorAttribution.step_of(error)
  end

  test "pruning runs as a job" do
    log = Web::Container.error_log
    log.record(origin: Administration::ErrorOrigin::UNATTRIBUTED, step: nil, occurred_at: 3.weeks.ago,
      summary: "RuntimeError: old", description: "", technical_detail: "")
    log.record(origin: Administration::ErrorOrigin::UNATTRIBUTED, step: nil, occurred_at: 1.minute.ago,
      summary: "RuntimeError: recent", description: "", technical_detail: "")

    PruneErrorReportsJob.perform_now

    assert_equal [ "RuntimeError: recent" ], Persistence::ErrorReportRecord.pluck(:summary)
  end
end
