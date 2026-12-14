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

class DotsController < ApplicationController
  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step("UC08", only: :show) { { "full" => 3, "hidden" => 5 }.fetch(params[:scope].to_s, 1) }

  def show
    @musician = current_musician
    @empty_tunebook = false
    tune_id = Integer(params[:tune_id], 10)
    scope = params[:scope].to_s

    if scope == "hidden"
      history = Practising::Roles::SuggestionHistory.new(
        current_sign_in,
        history_repository: container.suggestion_history_repository
      )
      tune = current_tunebook.tunes.find { |t| t.id == tune_id }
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

    result = container.disclose_dots.call(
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
    @suggestion = Practising::Suggestion.new(sign_in: current_sign_in, tune: tune, tunebook: current_tunebook)
    @suggested_tune = tune
  end
end
