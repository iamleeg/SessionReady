module Web
  class Container
    def self.musician_repository
      Persistence::ActiveRecordMusicianRepository.new
    end

    def self.context_repository
      Persistence::ActiveRecordContextRepository.new(musician_repository: musician_repository)
    end

    def self.credential_manager
      Credentials::BcryptCredentialManager.new
    end

    def self.register_musician
      Authentication::RegisterMusician.new(
        musician_repository: musician_repository,
        context_repository: context_repository,
        credential_manager: credential_manager
      )
    end
  end
end
