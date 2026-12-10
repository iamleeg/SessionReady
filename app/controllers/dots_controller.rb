class DotsController < ApplicationController
  def show
    unless current_sign_in
      redirect_to root_path
      return
    end

    @musician = current_musician
    @empty_tunebook = false
    tune_id = Integer(params[:tune_id], 10)
    scope = params[:scope].to_s

    if scope == "hidden"
      history = Practising::Roles::SuggestionHistory.new(
        current_sign_in,
        history_repository: Web::Container.suggestion_history_repository(session: session)
      )
      tune = @musician.tunebook.tunes.find { |t| t.id == tune_id }
      unless tune && history.suggested_tune_ids.include?(tune_id)
        redirect_to suggestion_path
        return
      end

      suggest(tune)
      @disclosure_scope = nil
      @disclosed_dots = nil
      render "suggestions/show"
      return
    end

    result = Web::Container.disclose_dots(session: session).call(
      tune_id: tune_id,
      scope: scope
    )
    suggest(result.tune)
    @disclosure_scope = result.scope
    @disclosed_dots = result.dots
    @renderable_abc = result.renderable_abc
    render "suggestions/show"
  rescue ArgumentError, Practising::ContractError
    redirect_to suggestion_path
  end

  private

  def suggest(tune)
    @suggestion = Practising::Suggestion.new(sign_in: current_sign_in, tune: tune)
    @suggested_tune = tune
  end
end
