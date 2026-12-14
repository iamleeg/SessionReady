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

module Administration
  module Contexts
    # DCI Context for UC18 — View Error Reports. Every operation is a query (R8: looking changes nothing),
    # and each has the same precondition: the signed-in Musician is an Administrator.
    class ViewErrorReportsContext
      # «useCaseRealization»: Errors escaping this context are counted against UC18 (UC18 R2).
      USE_CASE = "UC18"

      def initialize(sign_in_repository:, error_log:)
        @sign_in_repository = sign_in_repository
        @error_log = error_log
      end

      #   post: result = self.errorLog.weeklyHistogram(now)
      def overview(now:)
        require_administrator!
        @error_log.weekly_histogram(now:)
      end

      #   post: result = self.errorLog.summaries()
      def use_case_summaries
        require_administrator!
        @error_log.summaries
      end

      #   post: result = self.errorLog.recentReports(origin, now)
      def recent_reports(origin:, now:)
        require_administrator!
        raise ContractError, "Precondition violated: origin is an ErrorOrigin" unless ErrorOrigin.valid?(origin)

        @error_log.recent_reports(origin:, now:)
      end

      #   post: result = self.errorLog.reportNumbered(number)
      def report(number:)
        require_administrator!
        @error_log.report_numbered(number)
      end

      private

      # pre: self.administrator.oclAsType(Authentication::Musician).isAdministrator and
      #      self.administrator.oclAsType(Authentication::Musician).signIns->notEmpty()
      def require_administrator!
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: administrator.signIns->notEmpty() (Administrator must be signed in)"
        end
        return if current_sign_in.musician.administrator?

        raise ContractError, "Precondition violated: administrator.isAdministrator"
      end
    end
  end
end
