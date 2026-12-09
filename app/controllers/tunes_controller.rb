class TunesController < ApplicationController
  LENGTH_PRESETS = %w[16 32 48 64].freeze

  def new
    unless current_sign_in
      redirect_to root_path
      return
    end

    @form = {}
  end

  def create
    unless current_sign_in
      redirect_to root_path
      return
    end

    length_preset = params[:length_preset].to_s
    effective_length = length_preset == "custom" ? params[:custom_length] : length_preset

    @form = {
      title: params[:title],
      key_tonic: params[:key_tonic],
      key_mode: params[:key_mode],
      tune_type: params[:tune_type],
      beats_per_bar: params[:beats_per_bar],
      beat_unit: params[:beat_unit],
      length_preset: length_preset,
      custom_length: params[:custom_length],
      dots: params[:dots]
    }

    result = Web::Container.add_tune_to_tunebook(session: session).call(
      title: params[:title],
      key_tonic: params[:key_tonic],
      key_mode: params[:key_mode],
      tune_type: params[:tune_type],
      beats_per_bar: params[:beats_per_bar],
      beat_unit: params[:beat_unit],
      length: effective_length,
      dots: params[:dots]
    )

    if result.success?
      redirect_to tunebook_path
    else
      @error_message = result.error_message
      render :new, status: :unprocessable_entity
    end
  end
end
