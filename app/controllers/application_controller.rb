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

class ApplicationController < ActionController::Base
  # First, so that its around_action sees every exception the other callbacks and the action raise (UC18).
  include Monitoring::UseCaseSteps::Controller

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # iMessage fetches link previews as an old Safari with crawler names appended, so let those through.
  allow_browser versions: :modern, unless: -> { request.user_agent.to_s.match?(/facebookexternalhit|Twitterbot/i) }

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :require_sign_in

  helper_method :current_sign_in, :current_musician

  # Every action requires a signed-in Musician unless its controller opts out.
  def self.allow_signed_out(**options)
    skip_before_action :require_sign_in, **options
  end

  private

  def require_sign_in
    redirect_to root_path unless current_sign_in
  end

  def container
    Web::Container.new(session: session)
  end

  def current_sign_in
    return @current_sign_in if defined?(@current_sign_in)

    @current_sign_in = container.sign_in_repository.current
  end

  def current_musician
    current_sign_in&.musician
  end
end
