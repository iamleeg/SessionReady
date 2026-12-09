module Persistence
  class ActiveRecordContextRepository < Authentication::Ports::ContextRepository
    def initialize(musician_repository: ActiveRecordMusicianRepository.new)
      @musician_repository = musician_repository
    end

    def save(context)
      raise Authentication::ContractError, "Expected an Authentication::Context" unless context.is_a?(Authentication::Context)
      raise Authentication::ContractError, "Context musician must be persisted" if context.musician.id.nil?

      record = ContextRecord.create!(musician_id: context.musician.id)
      Authentication::Context.new(id: record.id, musician: context.musician)
    end

    def find_by_id(id)
      return nil if id.nil?

      record = ContextRecord.find_by(id: id)
      return nil unless record

      musician = @musician_repository.find_by_id(record.musician_id)
      return nil unless musician

      Authentication::Context.new(id: record.id, musician: musician)
    end

    def delete(id)
      ContextRecord.where(id: id).delete_all
    end
  end
end
