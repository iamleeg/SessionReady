class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_context, :current_musician

  private

  def current_context
    return @current_context if defined?(@current_context)

    @current_context = Web::Container.context_repository.find_by_id(session[:context_id])
  end

  def current_musician
    current_context&.musician
  end
end
