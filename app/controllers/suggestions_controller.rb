class SuggestionsController < ApplicationController
  def show
    unless current_sign_in
      redirect_to root_path
      return
    end

    @musician = current_musician
    @result = Web::Container.view_suggested_tune(session: session).call
    @empty_tunebook = @result.empty_tunebook?
    @suggestion = @result.suggestion
    @suggested_tune = @suggestion&.tune
  end
end
