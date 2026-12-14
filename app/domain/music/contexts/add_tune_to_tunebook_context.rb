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
    # DCI Context for UC03 — Add Tune to Tunebook (Basic flow, A3 Duplicate Title, A5 Cancel).
    # Binds the signed-in Musician's Tunebook Data object to the TunebookCollection Role.
    class AddTuneToTunebookContext
      # «useCaseRealization»: Errors escaping this context are counted against UC03 (UC18 R2).
      USE_CASE = "UC03"

      Result = Data.define(:success, :tune, :error_code, :error_message, :derived_attributes) do
        def success?
          success
        end

        def self.success(tune:)
          new(success: true, tune: tune, error_code: nil, error_message: nil, derived_attributes: nil)
        end

        def self.failure(error_code:, error_message:, derived_attributes: nil)
          new(
            success: false,
            tune: nil,
            error_code: error_code,
            error_message: error_message,
            derived_attributes: derived_attributes
          )
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, abc_parser: nil)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @abc_parser = abc_parser
      end

      # Alternative flow A2 (Add from ABC Notation) & A4 (ABC cannot be parsed).
      def call_from_abc(raw_abc:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        raise ContractError, "AbcParser port is required for ABC import" unless @abc_parser

        parse_result = @abc_parser.parse(raw_abc)
        unless parse_result.success?
          return Result.failure(
            error_code: :abc_parse_failed,
            error_message: parse_result.error_message
          )
        end

        attrs = parse_result.attributes
        result = call(
          title: attrs[:title],
          key_tonic: attrs[:key_tonic],
          key_mode: attrs[:key_mode],
          tune_type: attrs[:tune_type],
          beats_per_bar: attrs[:beats_per_bar],
          beat_unit: attrs[:beat_unit],
          length: attrs[:length],
          dots: attrs[:dots]
        )

        return result if result.success?

        Result.failure(
          error_code: result.error_code,
          error_message: result.error_message,
          derived_attributes: attrs
        )
      end

      def call(
        title:,
        key_tonic: nil,
        key_mode: nil,
        tune_type: nil,
        beats_per_bar: nil,
        beat_unit: nil,
        length: nil,
        dots: nil
      )
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        normalized_title = title.to_s.strip
        if normalized_title.empty?
          return Result.failure(error_code: :missing_title, error_message: "Title is required.")
        end

        tonic = present_or_nil(key_tonic)
        mode = present_or_nil(key_mode)
        if tonic.nil? != mode.nil? || (tonic && !Music::TonicNote.valid?(tonic)) || (mode && !Music::Mode.valid?(mode))
          return Result.failure(
            error_code: :invalid_key_signature,
            error_message: "Key Signature requires both a valid Tonic Note and Mode."
          )
        end

        type = present_or_nil(tune_type)
        if type && !Music::TuneType.valid?(type)
          return Result.failure(error_code: :invalid_tune_type, error_message: "Type is not valid.")
        end

        parsed_beats = parse_optional_positive_int(beats_per_bar)
        parsed_unit = parse_optional_positive_int(beat_unit)
        if parsed_beats.nil? && parsed_unit.nil? && type
          default_ts = Music::TuneType.default_time_signature(type)
          parsed_beats, parsed_unit = default_ts if default_ts
        end

        if parsed_beats == :invalid || parsed_unit == :invalid || parsed_beats.nil? != parsed_unit.nil?
          return Result.failure(
            error_code: :invalid_time_signature,
            error_message: "Time Signature requires both positive Beats per Bar and Beat Unit."
          )
        end

        parsed_length = parse_optional_positive_int(length)
        if parsed_length == :invalid
          return Result.failure(
            error_code: :invalid_length,
            error_message: "Length must be a positive integer."
          )
        end

        tunebook_collection = Music::Roles::TunebookCollection.new(
          @tunebook_repository.owned_by(current_sign_in.musician),
          tunebook_repository: @tunebook_repository
        )

        if tunebook_collection.duplicate_title?(normalized_title)
          return Result.failure(
            error_code: :duplicate_title,
            error_message: "A Tune with that Title already exists in your Tunebook. Please disambiguate the Title."
          )
        end

        tune = Music::Tune.new(
          title: normalized_title,
          key_tonic: tonic,
          key_mode: mode,
          tune_type: type,
          beats_per_bar: parsed_beats,
          beat_unit: parsed_unit,
          length: parsed_length,
          dots: present_or_nil(dots),
          last_practised: nil,
          confidence: nil
        )

        saved_tune = tunebook_collection.add_tune(tune)
        Result.success(tune: saved_tune)
      end

      private

      def present_or_nil(value)
        str = value.to_s.strip
        str.empty? ? nil : str
      end

      def parse_optional_positive_int(value)
        return nil if value.nil?
        return value > 0 ? value : :invalid if value.is_a?(Integer)

        str = value.to_s.strip
        return nil if str.empty?
        return :invalid unless /\A\d+\z/.match?(str)

        int = str.to_i
        int > 0 ? int : :invalid
      end
    end
  end
end
