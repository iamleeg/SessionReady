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

    case params[:source]
    when "abc"
      handle_abc_submission
    when "thesession"
      handle_thesession_submission
    else
      handle_manual_submission
    end
  end

  def edit
    unless current_sign_in
      redirect_to root_path
      return
    end

    tune_id = Integer(params[:id], 10)
    @tune = current_musician.tunebook.tunes.find { |t| t.id == tune_id }
    unless @tune
      redirect_to tunebook_path
      return
    end

    @form = form_from_tune(@tune)
  rescue ArgumentError
    redirect_to tunebook_path
  end

  def update
    unless current_sign_in
      redirect_to root_path
      return
    end

    tune_id = Integer(params[:id], 10)
    @tune = current_musician.tunebook.tunes.find { |t| t.id == tune_id }
    unless @tune
      redirect_to tunebook_path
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
      abc_notation: params[:abc_notation]
    }

    result = Web::Container.update_tune(session: session).call(
      tune_id: tune_id,
      title: params[:title],
      key_tonic: params[:key_tonic],
      key_mode: params[:key_mode],
      tune_type: params[:tune_type],
      beats_per_bar: params[:beats_per_bar],
      beat_unit: params[:beat_unit],
      length: effective_length,
      abc_notation: params[:abc_notation]
    )

    if result.success?
      redirect_to tunebook_path, notice: "Updated '#{result.tune.title}'."
    else
      @error_message = result.error_message
      render :edit, status: :unprocessable_entity
    end
  rescue ArgumentError, Music::ContractError
    redirect_to tunebook_path
  end

  def destroy
    unless current_sign_in
      redirect_to root_path
      return
    end

    tune_id = Integer(params[:id], 10)
    result = Web::Container.remove_tune_from_tunebook(session: session).call(tune_id: tune_id)
    redirect_to tunebook_path, notice: "Removed '#{result.removed_tune.title}' from your Tunebook."
  rescue ArgumentError, Music::ContractError
    redirect_to tunebook_path
  end

  private

  def handle_thesession_submission
    @thesession_url = params[:thesession_url]
    result = Web::Container.import_tune_from_the_session(session: session).call(
      url: @thesession_url.to_s,
      setting_id: params[:setting_id]
    )

    if result.success?
      redirect_to tunebook_path
    elsif result.choose_setting?
      @tune_entry = result.tune_entry
      @source_url = result.source_url
      render :select_setting
    else
      @error_message = result.error_message
      @form = form_from_derived(result.derived_attributes)
      render :new, status: :unprocessable_entity
    end
  end

  def handle_abc_submission
    @abc_notation = params[:abc_notation]
    result = Web::Container.add_tune_to_tunebook(session: session).call_from_abc(raw_abc: @abc_notation.to_s)

    if result.success?
      redirect_to tunebook_path
    else
      @error_message = result.error_message
      @form = form_from_derived(result.derived_attributes)
      render :new, status: :unprocessable_entity
    end
  end

  def handle_manual_submission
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

  def form_from_derived(attrs)
    return {} unless attrs.is_a?(Hash)

    len_str = attrs[:length]&.to_s
    if len_str && LENGTH_PRESETS.include?(len_str)
      length_preset = len_str
      custom_length = nil
    elsif len_str
      length_preset = "custom"
      custom_length = len_str
    else
      length_preset = nil
      custom_length = nil
    end

    {
      title: attrs[:title],
      key_tonic: attrs[:key_tonic],
      key_mode: attrs[:key_mode],
      tune_type: attrs[:tune_type],
      beats_per_bar: attrs[:beats_per_bar],
      beat_unit: attrs[:beat_unit],
      length_preset: length_preset,
      custom_length: custom_length,
      dots: attrs[:dots]
    }
  end

  def form_from_tune(tune)
    base = form_from_derived(
      title: tune.title,
      key_tonic: tune.key_tonic,
      key_mode: tune.key_mode,
      tune_type: tune.tune_type,
      beats_per_bar: tune.beats_per_bar,
      beat_unit: tune.beat_unit,
      length: tune.length,
      dots: tune.dots
    )
    base.merge(abc_notation: tune.dots)
  end
end
