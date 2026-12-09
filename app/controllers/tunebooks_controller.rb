class TunebooksController < ApplicationController
  def show
    unless current_sign_in
      redirect_to root_path
      return
    end

    @musician = current_musician
    @tunebook = @musician.tunebook
  end
end
