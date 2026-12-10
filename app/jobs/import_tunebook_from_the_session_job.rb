class ImportTunebookFromTheSessionJob < ApplicationJob
  queue_as :default

  def perform(musician_id:, member_id:, tune_ids: nil)
    musician = Web::Container.musician_repository.find_by_id(musician_id)
    return unless musician

    Web::Container.import_tunebook_from_the_session.import_for_musician(
      musician: musician,
      member_id: member_id,
      tune_ids: tune_ids
    )
  end
end
