class TunebooksController < ApplicationController
  def show
    unless current_context
      redirect_to root_path
      return
    end

    @musician = current_musician
    @tunebook = @musician.tunebook
  end
end
