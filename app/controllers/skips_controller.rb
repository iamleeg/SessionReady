class SkipsController < ApplicationController
  def create
    unless current_sign_in
      redirect_to root_path
      return
    end

    tune_id = Integer(params[:tune_id], 10)
    Web::Container.skip_suggested_tune(session: session).call(tune_id: tune_id)

    redirect_to suggestion_path
  rescue ArgumentError, Practising::ContractError
    redirect_to suggestion_path
  end
end
