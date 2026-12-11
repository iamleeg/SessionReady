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

module Persistence
  class ActiveRecordSignInRepository < Authentication::Ports::SignInRepository
    def initialize(musician_repository: ActiveRecordMusicianRepository.new)
      @musician_repository = musician_repository
    end

    def save(sign_in)
      raise Authentication::ContractError, "Expected an Authentication::SignIn" unless sign_in.is_a?(Authentication::SignIn)
      raise Authentication::ContractError, "SignIn musician must be persisted" if sign_in.musician.id.nil?

      record = SignInRecord.create!(musician_id: sign_in.musician.id)
      Authentication::SignIn.new(id: record.id, musician: sign_in.musician)
    end

    def find_by_id(id)
      return nil if id.nil?

      record = SignInRecord.find_by(id: id)
      return nil unless record

      musician = @musician_repository.find_by_id(record.musician_id)
      return nil unless musician

      Authentication::SignIn.new(id: record.id, musician: musician)
    end

    def current
      record = SignInRecord.order(:id).last
      return nil unless record

      musician = @musician_repository.find_by_id(record.musician_id)
      return nil unless musician

      Authentication::SignIn.new(id: record.id, musician: musician)
    end

    def delete(id = nil)
      if id.nil?
        SignInRecord.delete_all
      else
        SignInRecord.where(id: id).delete_all
      end
    end

    def delete_others(sign_in)
      SignInRecord.where(musician_id: sign_in.musician.id).where.not(id: sign_in.id).delete_all
    end
  end
end
