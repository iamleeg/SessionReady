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
    # DCI Context for UC10 — Update Tune.
    # Re-derives metadata from ABC Notation when present (A2 on malformed ABC),
    # keeps manual metadata when ABC is absent/cleared (A3), rejects duplicate Titles (A1),
    # and preserves Last Practised and Confidence.
    class UpdateTuneContext
      # «useCaseRealization»: Errors escaping this context are counted against UC10 (UC18 R2).
      USE_CASE = "UC10"

      Result = Data.define(:status, :tune, :error_message) do
        def success?
          status == :success
        end

        def self.success(tune:)
          new(status: :success, tune: tune, error_message: nil)
        end

        def self.failure(status, message)
          new(status: status, tune: nil, error_message: message)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, abc_parser:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @abc_parser = abc_parser
      end

      def call(
        tune_id:,
        title: nil,
        key_tonic: nil,
        key_mode: nil,
        tune_type: nil,
        beats_per_bar: nil,
        beat_unit: nil,
        length: nil,
        abc_notation: nil
      )
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        tunebook = @tunebook_repository.owned_by(current_sign_in.musician)
        existing_tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless existing_tune
          raise ContractError, "Precondition violated: Tunebook must contain the Tune to be updated"
        end

        collection = Music::Roles::TunebookCollection.new(
          tunebook,
          tunebook_repository: @tunebook_repository
        )

        cleaned_abc = normalize_optional_string(abc_notation)

        if cleaned_abc
          parse_result = @abc_parser.parse(cleaned_abc)
          unless parse_result.success?
            return Result.failure(:invalid_abc, parse_result.error_message)
          end

          derived = parse_result.attributes
          effective_title = normalize_optional_string(title) || derived[:title]
          attrs = {
            title: effective_title,
            key_tonic: derived[:key_tonic],
            key_mode: derived[:key_mode],
            tune_type: derived[:tune_type],
            beats_per_bar: derived[:beats_per_bar],
            beat_unit: derived[:beat_unit],
            length: derived[:length],
            dots: derived[:dots]
          }
        else
          effective_title = normalize_optional_string(title)
          eff_type = normalize_optional_string(tune_type)
          eff_beats = parse_optional_positive_int(beats_per_bar)
          eff_unit = parse_optional_positive_int(beat_unit)

          if eff_beats.nil? && eff_unit.nil? && eff_type
            default_ts = Music::TuneType::DEFAULT_TIME_SIGNATURES[eff_type]
            eff_beats, eff_unit = default_ts if default_ts
          end

          attrs = {
            title: effective_title,
            key_tonic: normalize_optional_string(key_tonic),
            key_mode: normalize_optional_string(key_mode),
            tune_type: eff_type,
            beats_per_bar: eff_beats,
            beat_unit: eff_unit,
            length: parse_optional_positive_int(length),
            dots: nil
          }
        end

        if attrs[:title].nil?
          return Result.failure(:invalid_details, "Title cannot be blank.")
        end

        if collection.duplicate_title_for_other_tune?(existing_tune.id, attrs[:title])
          return Result.failure(:duplicate_title, "A Tune with the Title '#{attrs[:title]}' already exists in your Tunebook. Please enter a different Title.")
        end

        begin
          updated_tune = Music::Tune.new(
            id: existing_tune.id,
            title: attrs[:title],
            key_tonic: attrs[:key_tonic],
            key_mode: attrs[:key_mode],
            tune_type: attrs[:tune_type],
            beats_per_bar: attrs[:beats_per_bar],
            beat_unit: attrs[:beat_unit],
            length: attrs[:length],
            dots: attrs[:dots],
            last_practised: existing_tune.last_practised,
            confidence: existing_tune.confidence
          )
        rescue Music::ContractError => e
          return Result.failure(:invalid_details, e.message)
        end

        saved = collection.update_tune(existing_tune, updated_tune)
        Result.success(tune: saved)
      end

      private

      def normalize_optional_string(value)
        return nil if value.nil?

        trimmed = value.to_s.strip
        trimmed.empty? ? nil : trimmed
      end

      def parse_optional_positive_int(value)
        return nil if value.nil? || value.to_s.strip.empty?
        return value if value.is_a?(Integer)

        Integer(value.to_s.strip, 10)
      rescue ArgumentError
        -1
      end
    end
  end
end
