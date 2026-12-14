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

module Music
  module Contexts
    # DCI Context for UC13 / UC03 A1 — Import Tune from thesession.org.
    # Validates URL, looks up the Tune via cache-first TheSessionCatalog, asks Musician to pick
    # a setting when multiple exist, parses ABC in an isolated subprocess, and adds via TunebookCollection.
    class ImportTuneFromTheSessionContext
      # «useCaseRealization»: Errors escaping this context are counted against UC13 (UC18 R2).
      USE_CASE = "UC13"

      SettingOption = Data.define(:setting_id, :label, :raw_abc, :renderable_abc)

      Result = Data.define(:status, :tune, :tune_entry, :source_url, :dots_display_mode, :setting_options, :error_code, :error_message, :derived_attributes) do
        def success?
          status == :success
        end

        def choose_setting?
          status == :choose_setting
        end

        def self.success(tune:)
          new(status: :success, tune: tune, tune_entry: nil, source_url: nil, dots_display_mode: nil, setting_options: nil, error_code: nil, error_message: nil, derived_attributes: nil)
        end

        def self.choose_setting(tune_entry:, source_url:, dots_display_mode:, setting_options:)
          new(status: :choose_setting, tune: nil, tune_entry: tune_entry, source_url: source_url, dots_display_mode: dots_display_mode, setting_options: setting_options, error_code: nil, error_message: nil, derived_attributes: nil)
        end

        def self.failure(error_code:, error_message:, derived_attributes: nil)
          new(status: :failure, tune: nil, tune_entry: nil, source_url: nil, dots_display_mode: nil, setting_options: nil, error_code: error_code, error_message: error_message, derived_attributes: derived_attributes)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, catalog:, abc_parser:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @catalog = catalog
        @abc_parser = abc_parser
      end

      def call(url:, setting_id: nil)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        parsed_url = Music::TheSessionUrl.parse(url)
        unless parsed_url
          return Result.failure(
            error_code: :invalid_url,
            error_message: "The URL is not a valid thesession.org URL."
          )
        end

        catalog_result = @catalog.fetch_tune(parsed_url.tune_id)
        unless catalog_result.success?
          return Result.failure(
            error_code: catalog_result.error_code || :fetch_failed,
            error_message: catalog_result.error_message || "The Tune could not be fetched from thesession.org."
          )
        end

        entry = catalog_result.tune_entry
        requested_id = parse_setting_id(setting_id) || parsed_url.setting_id

        chosen_setting =
          if requested_id
            entry.settings.find { |s| s.setting_id == requested_id }
          elsif entry.settings.size > 1
            preference_holder = Authentication::Roles::DotsDisplayPreferenceHolder.new(current_sign_in.musician)
            return Result.choose_setting(
              tune_entry: entry,
              source_url: url,
              dots_display_mode: preference_holder.dots_display_mode,
              setting_options: build_setting_options(entry)
            )
          else
            entry.settings.first
          end

        unless chosen_setting
          return Result.failure(
            error_code: :invalid_setting,
            error_message: "Selected ABC setting was not found for this Tune."
          )
        end

        full_abc = Music::TheSessionSettingFormatter.build_abc_document(entry, chosen_setting)
        add_result = Music::Contexts::AddTuneToTunebookContext.new(
          sign_in_repository: @sign_in_repository,
          tunebook_repository: @tunebook_repository,
          abc_parser: @abc_parser
        ).call_from_abc(raw_abc: full_abc)

        if add_result.success?
          Result.success(tune: add_result.tune)
        else
          Result.failure(
            error_code: add_result.error_code,
            error_message: add_result.error_message,
            derived_attributes: add_result.derived_attributes
          )
        end
      end

      private

      def parse_setting_id(value)
        int = value.to_i
        int > 0 ? int : nil
      end

      def build_setting_options(entry)
        entry.settings.map do |setting|
          SettingOption.new(
            setting_id: setting.setting_id,
            label: setting.key || "Setting #{setting.setting_id}",
            raw_abc: setting.abc,
            renderable_abc: Music::TheSessionSettingFormatter.build_abc_document(entry, setting)
          )
        end
      end
    end
  end
end
