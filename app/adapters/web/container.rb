module Web
  class Container
    def self.musician_repository
      Persistence::ActiveRecordMusicianRepository.new
    end

    def self.tunebook_repository
      Persistence::ActiveRecordTunebookRepository.new
    end

    def self.context_repository(session: nil)
      if session
        Web::RailsSessionContextRepository.new(
          session: session,
          musician_repository: musician_repository
        )
      else
        Persistence::ActiveRecordContextRepository.new(
          musician_repository: musician_repository
        )
      end
    end

    def self.credential_manager
      Credentials::BcryptCredentialManager.new
    end

    def self.register_musician(session: nil)
      Authentication::RegisterMusician.new(
        musician_repository: musician_repository,
        context_repository: context_repository(session: session),
        credential_manager: credential_manager
      )
    end

    def self.log_in_musician(session: nil)
      Authentication::LogInMusician.new(
        musician_repository: musician_repository,
        context_repository: context_repository(session: session),
        credential_manager: credential_manager
      )
    end

    def self.log_out_musician(session: nil)
      Authentication::LogOutMusician.new(
        context_repository: context_repository(session: session)
      )
    end

    def self.update_credentials(session: nil)
      Authentication::UpdateCredentials.new(
        context_repository: context_repository(session: session),
        musician_repository: musician_repository,
        credential_manager: credential_manager
      )
    end
  end
end
