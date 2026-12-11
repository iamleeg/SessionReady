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

module Web
  # Driven adapter implementing Authentication::Ports::SignInRepository for a web browser.
  # The Rails session identifies which SignIn is the browser's current one; whether that SignIn
  # still exists is decided by the server-side records, so a copied cookie doesn't outlive it.
  class RailsSessionSignInRepository < Authentication::Ports::SignInRepository
    # Not :authentication_sign_in, whose cookies hold ids that were never recorded on the server.
    SESSION_KEY = :recorded_sign_in

    def initialize(session:, sign_in_records:)
      @session = session
      @sign_in_records = sign_in_records
    end

    def save(sign_in)
      saved = @sign_in_records.save(sign_in)
      replaced = current
      @sign_in_records.delete(replaced.id) if replaced

      @session[SESSION_KEY] = { "id" => saved.id, "musician_id" => saved.musician.id }
      saved
    end

    def current
      data = @session[SESSION_KEY]
      return nil unless data.is_a?(Hash)

      sign_in = @sign_in_records.find_by_id(data["id"])
      sign_in if sign_in && sign_in.musician.id == data["musician_id"]
    end

    def find_by_id(id)
      return nil if id.nil?

      active = current
      active && active.id == id ? active : nil
    end

    def delete(id = nil)
      active_id = current&.id
      return unless id.nil? || active_id.nil? || active_id == id

      @sign_in_records.delete(active_id) if active_id
      @session.delete(SESSION_KEY)
    end

    def delete_others(sign_in)
      @sign_in_records.delete_others(sign_in)
    end
  end
end
