class TunebooksController < ApplicationController
  def show
    unless current_sign_in
      redirect_to root_path
      return
    end

    @musician = current_musician
    page = [ params[:page].to_i, 1 ].max
    @result = Web::Container.view_tunebook(session: session).call(
      sort_by: params[:sort].presence || Music::TunebookSortField::DEFAULT,
      direction: params[:direction].presence || Music::SortDirection::DEFAULT,
      page: page
    )
    @tunebook = @result.tunebook
    @tunes = @result.tunes
  end
end
