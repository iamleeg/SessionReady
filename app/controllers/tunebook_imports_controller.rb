class TunebookImportsController < ApplicationController
  def new
    unless current_sign_in
      redirect_to root_path
      return
    end
  end

  def create
    unless current_sign_in
      redirect_to root_path
      return
    end

    if params[:confirm_member_id].present?
      member_id = Integer(params[:confirm_member_id], 10)
      tune_ids = Array(params[:tune_ids]).map(&:to_i).select { |id| id > 0 }.uniq

      ImportTunebookFromTheSessionJob.perform_later(
        musician_id: current_musician.id,
        member_id: member_id,
        tune_ids: tune_ids.presence
      )

      count_text = tune_ids.any? ? "#{tune_ids.size} #{'tune'.pluralize(tune_ids.size)}" : "tunes"
      redirect_to tunebook_path,
                  notice: "Importing #{count_text} from thesession.org tunebook ##{member_id} in the background. Refresh shortly to see your Tunes."
    else
      @source = params[:source].to_s
      result = Web::Container.import_tunebook_from_the_session(session: session).preview(source: @source)
      if result.success?
        @member_id = result.member_id
        @tune_ids = result.tune_ids
        @tune_count = result.tune_ids.size
        render :new
      else
        @error_message = result.error_message
        render :new, status: :unprocessable_entity
      end
    end
  rescue ArgumentError
    redirect_to new_tunebook_import_path
  end
end
