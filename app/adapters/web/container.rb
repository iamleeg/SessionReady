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
  class Container
    cattr_accessor :the_session_http_client_override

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

    def self.update_profile_preferences(session: nil)
      Authentication::Contexts::UpdateProfilePreferencesContext.new(
        sign_in_repository: sign_in_repository(session: session),
        musician_repository: musician_repository
      )
    end

    def self.change_shortcut_preference(session: nil)
      Authentication::Contexts::ChangeShortcutPreferenceContext.new(
        sign_in_repository: sign_in_repository(session: session),
        musician_repository: musician_repository
      )
    end

    def self.abc_parser
      Abc::SubprocessAbcParser.new
    end

    def self.the_session_cache_store
      TheSession::LocalCacheStore.new
    end

    def self.the_session_http_client
      the_session_http_client_override || TheSession::HttpClient.new
    end

    def self.the_session_catalog
      TheSession::CachedCatalog.new(
        cache_store: the_session_cache_store,
        http_client: the_session_http_client
      )
    end

    def self.add_tune_to_tunebook(session: nil)
      Music::Contexts::AddTuneToTunebookContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository,
        abc_parser: abc_parser
      )
    end

    def self.import_tune_from_the_session(session: nil)
      Music::Contexts::ImportTuneFromTheSessionContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository,
        catalog: the_session_catalog,
        abc_parser: abc_parser
      )
    end

    def self.import_tunebook_from_the_session(session: nil)
      Music::Contexts::ImportTunebookFromTheSessionContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository,
        catalog: the_session_catalog,
        abc_parser: abc_parser
      )
    end

    def self.view_tunebook(session: nil)
      Music::Contexts::ViewTunebookContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository
      )
    end

    def self.remove_tune_from_tunebook(session: nil)
      Music::Contexts::RemoveTuneFromTunebookContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository
      )
    end

    def self.update_tune(session: nil)
      Music::Contexts::UpdateTuneContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository,
        abc_parser: abc_parser
      )
    end

    def self.suggestion_history_repository(session:)
      Web::RailsSessionSuggestionHistoryRepository.new(session: session)
    end

    def self.view_suggested_tune(session:)
      Practising::Contexts::ViewSuggestedTuneContext.new(
        sign_in_repository: sign_in_repository(session: session),
        suggestion_history_repository: suggestion_history_repository(session: session)
      )
    end

    def self.record_practice(session:)
      Practising::Contexts::RecordPracticeContext.new(
        sign_in_repository: sign_in_repository(session: session),
        tunebook_repository: tunebook_repository,
        suggestion_history_repository: suggestion_history_repository(session: session)
      )
    end

    def self.skip_suggested_tune(session:)
      Practising::Contexts::SkipSuggestedTuneContext.new(
        sign_in_repository: sign_in_repository(session: session),
        suggestion_history_repository: suggestion_history_repository(session: session)
      )
    end

    def self.disclose_dots(session:)
      Practising::Contexts::DiscloseDotsContext.new(
        sign_in_repository: sign_in_repository(session: session),
        suggestion_history_repository: suggestion_history_repository(session: session)
      )
    end
  end
end
