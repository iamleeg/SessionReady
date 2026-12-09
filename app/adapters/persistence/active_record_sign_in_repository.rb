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
  end
end
