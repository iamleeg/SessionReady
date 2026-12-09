class SuggestionsController < ApplicationController
  def show
    unless current_sign_in
      redirect_to root_path
      return
    end

    @musician = current_musician
    @result = Web::Container.view_suggested_tune(session: session).call
    @suggested_tune = @result.tune if @result.success?
  end
end
