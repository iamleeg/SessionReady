class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_sign_in, :current_musician

  private

  def current_sign_in
    return @current_sign_in if defined?(@current_sign_in)

    @current_sign_in = Web::Container.sign_in_repository(session: session).current
  end

  def current_musician
    current_sign_in&.musician
  end
end
