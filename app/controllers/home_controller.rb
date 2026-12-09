class HomeController < ApplicationController
  def index
    return unless current_sign_in

    if current_musician.tunebook.empty?
      redirect_to tunebook_path
    else
      redirect_to suggestion_path
    end
  end
end
