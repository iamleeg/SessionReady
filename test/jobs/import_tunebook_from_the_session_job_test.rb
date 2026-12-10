require "test_helper"

class ImportTunebookFromTheSessionJobTest < ActiveJob::TestCase
  test "enqueues and performs background Tunebook import for a Musician" do
    musician = Web::Container.musician_repository.save(
      Authentication::Musician.new(username: "jobber", credentials: "digest")
    )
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
    assert_equal [ "The Kesh Jig" ], reloaded.tunebook.tunes.map(&:title)
  end
end
