class SuggestionsController < ApplicationController
  def show
    unless current_context
      redirect_to root_path
      return
    end

    @musician = current_musician
    if @musician.tunebook.empty?
      redirect_to tunebook_path
      return
    end

    @suggested_tune = @musician.tunebook.tunes.first
  end
end
