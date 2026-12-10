class PracticesController < ApplicationController
  def create
    unless current_sign_in
      redirect_to root_path
      return
    end

    tune_id = Integer(params[:tune_id], 10)
    confidence = params[:confidence].present? ? Integer(params[:confidence], 10) : nil

    Web::Container.record_practice(session: session).call(
      tune_id: tune_id,
      confidence: confidence
    )

    redirect_to suggestion_path
  rescue ArgumentError, Practising::ContractError
    redirect_to suggestion_path
  end
end
