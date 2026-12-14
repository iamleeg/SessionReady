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

require "uri"

module Music
  module Contexts
    # DCI Context for UC04 — Import Tunebook from thesession.org.
    # Fetches the member's Tune ID list from thesession.org, then resolves each Tune
    # via the cache-first TheSessionCatalog (dump cache first, live API on miss).
    # Enriches existing title-only Tunes while preserving their practice history,
    # and skips Tunes that already have metadata or Dots.
    class ImportTunebookFromTheSessionContext
      # «useCaseRealization»: Errors escaping this context are counted against UC04 (UC18 R2).
      USE_CASE = "UC04"

      PreviewResult = Data.define(:status, :member_id, :tune_ids, :error_message) do
        def success?
          status == :success
        end

        def self.success(member_id:, tune_ids:)
          new(status: :success, member_id: member_id, tune_ids: tune_ids, error_message: nil)
        end

        def self.failure(status, message)
          new(status: status, member_id: nil, tune_ids: [], error_message: message)
        end
      end

      ImportResult = Data.define(:status, :imported_count, :enriched_count, :skipped_count, :failed_count, :error_message) do
        def success?
          status == :success
        end

        def total_imported_count
          imported_count + enriched_count
        end

        def self.success(imported_count:, enriched_count:, skipped_count:, failed_count:)
          new(
            status: :success,
            imported_count: imported_count,
            enriched_count: enriched_count,
            skipped_count: skipped_count,
            failed_count: failed_count,
            error_message: nil
          )
        end

        def self.failure(status, message)
          new(
            status: status,
            imported_count: 0,
            enriched_count: 0,
            skipped_count: 0,
            failed_count: 0,
            error_message: message
          )
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, catalog:, abc_parser:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @catalog = catalog
        @abc_parser = abc_parser
      end

      def preview(source:)
        ensure_signed_in!

        member_id = parse_member_id(source)
        unless member_id
          return PreviewResult.failure(
            :invalid_source,
            "Please enter a valid thesession.org Member ID or Tunebook URL (e.g. https://thesession.org/members/56194/tunebook)."
          )
        end

        tb_result = @catalog.fetch_member_tunebook(member_id)
        unless tb_result.success?
          return PreviewResult.failure(:fetch_failed, tb_result.error_message)
        end

        PreviewResult.success(member_id: tb_result.member_id, tune_ids: tb_result.tune_ids)
      end

      def import(member_id:, tune_ids: nil)
        current_sign_in = ensure_signed_in!
        import_for_musician(musician: current_sign_in.musician, member_id: member_id, tune_ids: tune_ids)
      end

      def import_for_musician(musician:, member_id:, tune_ids: nil)
        id = parse_member_id(member_id.to_s)
        unless id
          return ImportResult.failure(:invalid_source, "Invalid thesession.org Member ID.")
        end

        resolved_ids =
          if tune_ids.is_a?(Array) && tune_ids.any?
            tune_ids.map(&:to_i).select { |tid| tid > 0 }.uniq
          else
            tb_result = @catalog.fetch_member_tunebook(id)
            unless tb_result.success?
              return ImportResult.failure(:fetch_failed, tb_result.error_message)
            end
            tb_result.tune_ids
          end

        tunebook = @tunebook_repository.owned_by(musician)
        existing_by_title = tunebook.tunes.each_with_object({}) { |t, h| h[t.title] = t }

        imported_count = 0
        enriched_count = 0
        skipped_count = 0
        failed_count = 0

        resolved_ids.each do |tune_id|
          cat_result = @catalog.fetch_tune(tune_id)
          unless cat_result.success? && cat_result.tune_entry&.settings&.any?
            failed_count += 1
            next
          end

          entry = cat_result.tune_entry
          setting = entry.settings.first
          full_abc = build_full_abc(entry, setting)
          parse_result = @abc_parser.parse(full_abc)
          unless parse_result.success?
            failed_count += 1
            next
          end

          derived = parse_result.attributes
          title = derived[:title]
          existing = existing_by_title[title]

          if existing.nil?
            new_tune = Music::Tune.new(
              title: title,
              key_tonic: derived[:key_tonic],
              key_mode: derived[:key_mode],
              tune_type: derived[:tune_type],
              beats_per_bar: derived[:beats_per_bar],
              beat_unit: derived[:beat_unit],
              length: derived[:length],
              dots: derived[:dots]
            )
            collection = Music::Roles::TunebookCollection.new(
              Music::Tunebook.new(id: tunebook.id, owner_id: tunebook.owner_id, tunes: existing_by_title.values),
              tunebook_repository: @tunebook_repository
            )
            saved = collection.add_tune(new_tune)
            existing_by_title[saved.title] = saved
            imported_count += 1
          elsif existing.title_only?
            enriched_tune = Music::Tune.new(
              id: existing.id,
              title: existing.title,
              key_tonic: derived[:key_tonic],
              key_mode: derived[:key_mode],
              tune_type: derived[:tune_type],
              beats_per_bar: derived[:beats_per_bar],
              beat_unit: derived[:beat_unit],
              length: derived[:length],
              dots: derived[:dots],
              last_practised: existing.last_practised,
              confidence: existing.confidence
            )
            collection = Music::Roles::TunebookCollection.new(
              Music::Tunebook.new(id: tunebook.id, owner_id: tunebook.owner_id, tunes: existing_by_title.values),
              tunebook_repository: @tunebook_repository
            )
            saved = collection.update_tune(existing, enriched_tune)
            existing_by_title[saved.title] = saved
            enriched_count += 1
          else
            skipped_count += 1
          end
        rescue Music::ContractError
          failed_count += 1
        end

        ImportResult.success(
          imported_count: imported_count,
          enriched_count: enriched_count,
          skipped_count: skipped_count,
          failed_count: failed_count
        )
      end

      def parse_member_id(source)
        raw = source.to_s.strip
        return nil if raw.empty?

        if /\A\d+\z/.match?(raw)
          id = raw.to_i
          return id > 0 ? id : nil
        end

        uri = URI.parse(raw)
        return nil unless %w[http https].include?(uri.scheme)
        return nil unless uri.host&.downcase == "thesession.org" || uri.host&.downcase == "www.thesession.org"

        match = uri.path.match(%r{\A/members/(\d+)(?:/tunebook)?/?\z})
        return nil unless match

        id = match[1].to_i
        id > 0 ? id : nil
      rescue URI::InvalidURIError
        nil
      end

      private

      def ensure_signed_in!
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Authentication::SignIn.allInstances()->notEmpty()"
        end

        current_sign_in
      end

      def build_full_abc(entry, setting)
        abc = setting.abc.to_s.strip.gsub(/!(?=\s|\z)/, "\n").gsub(/\n[ \t]+/, "\n")
        return abc if abc.match?(/^T:/m) && abc.match?(/^K:/m)

        meter = setting.meter.presence
        if meter.nil? && entry.tune_type.present?
          default_ts = Music::TuneType::DEFAULT_TIME_SIGNATURES[entry.tune_type]
          meter = "#{default_ts[0]}/#{default_ts[1]}" if default_ts
        end

        headers = []
        headers << "X: 1" unless abc.match?(/^X:/m)
        headers << "T: #{entry.name}" unless abc.match?(/^T:/m)
        headers << "R: #{entry.tune_type}" if entry.tune_type.present? && !abc.match?(/^R:/m)
        headers << "M: #{meter}" if meter.present? && !abc.match?(/^M:/m)
        headers << "K: #{setting.key || 'Cmaj'}" unless abc.match?(/^K:/m)
        "#{headers.join("\n")}\n#{abc}"
      end
    end
  end
end
