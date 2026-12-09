module Web
  class Container
    def self.musician_repository
      Persistence::ActiveRecordMusicianRepository.new
    end

    def self.tunebook_repository
      Persistence::ActiveRecordTunebookRepository.new
    end

    def self.sign_in_repository(session: nil)
      if session
        Web::RailsSessionSignInRepository.new(
          session: session,
          musician_repository: musician_repository
        )
      else
        Persistence::ActiveRecordSignInRepository.new(
          musician_repository: musician_repository
        )
      end
    end

    def self.credential_manager
      Credentials::BcryptCredentialManager.new
    end

    def self.register_musician(session: nil)
      Authentication::Contexts::RegisterMusicianContext.new(
        musician_repository: musician_repository,
        sign_in_repository: sign_in_repository(session: session),
        credential_manager: credential_manager
      )
    end

    def self.log_in_musician(session: nil)
      Authentication::Contexts::LogInMusicianContext.new(
        musician_repository: musician_repository,
        sign_in_repository: sign_in_repository(session: session),
        credential_manager: credential_manager
      )
    end

    def self.log_out_musician(session: nil)
      Authentication::Contexts::LogOutMusicianContext.new(
        sign_in_repository: sign_in_repository(session: session)
      )
    end

    def self.update_credentials(session: nil)
      Authentication::Contexts::UpdateCredentialsContext.new(
        sign_in_repository: sign_in_repository(session: session),
        musician_repository: musician_repository,
        credential_manager: credential_manager
      )
    end

    def self.delete_account(session: nil)
      Authentication::Contexts::DeleteAccountContext.new(
        sign_in_repository: sign_in_repository(session: session),
        musician_repository: musician_repository,
        tunebook_repository: tunebook_repository
      )
    end

    def self.abc_parser
      Abc::SubprocessAbcParser.new
    end

    def self.add_tune_to_tunebook(session: nil)
      Music::Contexts::AddTuneToTunebookContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository,
        abc_parser: abc_parser
      )
    end
  end
end
