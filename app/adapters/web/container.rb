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
  # Wires the domain's contexts to their adapters, on behalf of one browser session (if there is one).
  class Container
    # Shared by every request, so only stateless adapters belong here.
    cattr_reader :musician_repository, default: Persistence::ActiveRecordMusicianRepository.new
    cattr_reader :tunebook_repository, default: Persistence::ActiveRecordTunebookRepository.new
    cattr_reader :unit_of_work, default: Persistence::ActiveRecordUnitOfWork.new
    cattr_reader :credential_manager, default: Credentials::BcryptCredentialManager.new
    cattr_reader :abc_parser, default: Abc::SubprocessAbcParser.new
    cattr_reader :the_session_cache_store, default: TheSession::LocalCacheStore.new
    cattr_reader :error_log, default: Persistence::ActiveRecordErrorLog.new
    cattr_reader :cache_lookup_log, default: Persistence::ActiveRecordCacheLookupLog.new
    # Counts recent sign-in attempts from each source (UC02 R1). Must be shared by every web process,
    # so it is the Rails cache unless the environment names a store of its own.
    cattr_reader :sign_in_attempt_store,
      default: ActiveSupport::Cache.lookup_store(Rails.configuration.x.sign_in_attempt_store || Rails.cache)

    cattr_accessor :the_session_http_client_override

    def initialize(session: nil)
      @session = session
    end

    def sign_in_repository
      records = Persistence::ActiveRecordSignInRepository.new(musician_repository:)
      return records unless @session

      Web::RailsSessionSignInRepository.new(session: @session, sign_in_records: records)
    end

    def suggestion_history_repository
      Web::RailsSessionSuggestionHistoryRepository.new(session: @session)
    end

    # Music's side of every Musician's account (dependency inversion: Authentication declares the port).
    def account_holdings
      Music::TunebookHoldings.new(tunebook_repository:)
    end

    def register_musician
      Authentication::Contexts::RegisterMusicianContext.new(
        musician_repository:, sign_in_repository:, credential_manager:, account_holdings:, unit_of_work:
      )
    end

    def log_in_musician
      Authentication::Contexts::LogInMusicianContext.new(
        musician_repository:, sign_in_repository:, credential_manager:
      )
    end

    def log_out_musician
      Authentication::Contexts::LogOutMusicianContext.new(sign_in_repository:)
    end

    def update_credentials
      Authentication::Contexts::UpdateCredentialsContext.new(
        sign_in_repository:, musician_repository:, credential_manager:
      )
    end

    def delete_account
      Authentication::Contexts::DeleteAccountContext.new(
        sign_in_repository:, musician_repository:, account_holdings:, unit_of_work:
      )
    end

    def update_profile_preferences
      Authentication::Contexts::UpdateProfilePreferencesContext.new(sign_in_repository:, musician_repository:)
    end

    def change_shortcut_preference
      Authentication::Contexts::ChangeShortcutPreferenceContext.new(sign_in_repository:, musician_repository:)
    end

    def view_error_reports
      Administration::Contexts::ViewErrorReportsContext.new(sign_in_repository:, error_log:)
    end

    def view_thesession_cache_performance
      Administration::Contexts::ViewTheSessionCachePerformanceContext.new(sign_in_repository:, cache_lookup_log:)
    end

    def view_musician_count
      Administration::Contexts::ViewMusicianCountContext.new(sign_in_repository:, musician_repository:)
    end

    def add_tune_to_tunebook
      Music::Contexts::AddTuneToTunebookContext.new(sign_in_repository:, tunebook_repository:, abc_parser:)
    end

    def import_tune_from_the_session
      Music::Contexts::ImportTuneFromTheSessionContext.new(
        sign_in_repository:, tunebook_repository:, catalog: the_session_catalog, abc_parser:
      )
    end

    def import_tunebook_from_the_session
      Music::Contexts::ImportTunebookFromTheSessionContext.new(
        sign_in_repository:, tunebook_repository:, catalog: the_session_catalog, abc_parser:
      )
    end

    def view_tunebook
      Music::Contexts::ViewTunebookContext.new(sign_in_repository:, tunebook_repository:)
    end

    def remove_tune_from_tunebook
      Music::Contexts::RemoveTuneFromTunebookContext.new(sign_in_repository:, tunebook_repository:)
    end

    def update_tune
      Music::Contexts::UpdateTuneContext.new(sign_in_repository:, tunebook_repository:, abc_parser:)
    end

    def view_suggested_tune
      Practising::Contexts::ViewSuggestedTuneContext.new(sign_in_repository:, tunebook_repository:, suggestion_history_repository:)
    end

    def record_practice
      Practising::Contexts::RecordPracticeContext.new(
        sign_in_repository:, tunebook_repository:, suggestion_history_repository:
      )
    end

    def skip_suggested_tune
      Practising::Contexts::SkipSuggestedTuneContext.new(sign_in_repository:, tunebook_repository:, suggestion_history_repository:)
    end

    def disclose_dots
      Practising::Contexts::DiscloseDotsContext.new(sign_in_repository:, tunebook_repository:, suggestion_history_repository:)
    end

    private

    def the_session_catalog
      TheSession::CachedCatalog.new(cache_store: the_session_cache_store, http_client: the_session_http_client)
    end

    # Looked up every time, because tests override it while the app is running.
    def the_session_http_client
      the_session_http_client_override || TheSession::HttpClient.new
    end
  end
end
