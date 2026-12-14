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

module Persistence
  class ActiveRecordTunebookRepository < Music::Ports::TunebookRepository
    def find_by_id(id)
      record = TunebookRecord.includes(:tunes).find_by(id: id)
      return nil unless record

      to_domain(record)
    end

    def find_for_owner(musician_id)
      record = TunebookRecord.includes(:tunes).find_by(musician_id:)
      record && to_domain(record)
    end

    def create_for_owner(musician_id)
      to_domain(TunebookRecord.create!(musician_id:))
    end

    def delete_for_owner(musician_id)
      TunebookRecord.find_by(musician_id:)&.destroy!
    end

    def add_tune(tunebook_id, tune)
      raise Music::ContractError, "Expected a Music::Tune" unless tune.is_a?(Music::Tune)

      record = TunebookRecord.find(tunebook_id)
      tune_record = record.tunes.create!(
        title: tune.title,
        key_tonic: tune.key_tonic,
        key_mode: tune.key_mode,
        tune_type: tune.tune_type,
        beats_per_bar: tune.beats_per_bar,
        beat_unit: tune.beat_unit,
        length: tune.length,
        dots: tune.dots,
        last_practised: tune.last_practised,
        confidence: tune.confidence
      )
      tune_to_domain(tune_record)
    rescue ActiveRecord::RecordNotUnique
      raise Music::ContractError, "Invariant violated: Tunebook.tunes->isUnique(t | t.title)"
    end

    def record_practice(tunebook_id, tune_id, last_practised:, confidence:)
      record = TunebookRecord.find(tunebook_id)
      tune_record = record.tunes.find(tune_id)
      tune_record.update!(last_practised: last_practised, confidence: confidence)
      tune_to_domain(tune_record)
    end

    ORDER_CLAUSES = {
      [ "last_practised", "asc" ] => "CASE WHEN last_practised IS NULL THEN 0 ELSE 1 END ASC, last_practised ASC, LOWER(title) ASC, id ASC",
      [ "last_practised", "desc" ] => "CASE WHEN last_practised IS NULL THEN 1 ELSE 0 END ASC, last_practised DESC, LOWER(title) ASC, id ASC",
      [ "title", "asc" ] => "LOWER(title) ASC, id ASC",
      [ "title", "desc" ] => "LOWER(title) DESC, id DESC",
      [ "key", "asc" ] => "CASE WHEN key_tonic IS NULL THEN 1 ELSE 0 END ASC, key_tonic ASC, key_mode ASC, LOWER(title) ASC, id ASC",
      [ "key", "desc" ] => "CASE WHEN key_tonic IS NULL THEN 1 ELSE 0 END ASC, key_tonic DESC, key_mode DESC, LOWER(title) ASC, id ASC",
      [ "type", "asc" ] => "CASE WHEN tune_type IS NULL AND beats_per_bar IS NULL THEN 1 ELSE 0 END ASC, tune_type ASC, beats_per_bar ASC, beat_unit ASC, LOWER(title) ASC, id ASC",
      [ "type", "desc" ] => "CASE WHEN tune_type IS NULL AND beats_per_bar IS NULL THEN 1 ELSE 0 END ASC, tune_type DESC, beats_per_bar DESC, beat_unit DESC, LOWER(title) ASC, id ASC",
      [ "length", "asc" ] => "CASE WHEN length IS NULL THEN 1 ELSE 0 END ASC, length ASC, LOWER(title) ASC, id ASC",
      [ "length", "desc" ] => "CASE WHEN length IS NULL THEN 1 ELSE 0 END ASC, length DESC, LOWER(title) ASC, id ASC",
      [ "confidence", "asc" ] => "CASE WHEN confidence IS NULL THEN 1 ELSE 0 END ASC, confidence ASC, LOWER(title) ASC, id ASC",
      [ "confidence", "desc" ] => "CASE WHEN confidence IS NULL THEN 1 ELSE 0 END ASC, confidence DESC, LOWER(title) ASC, id ASC"
    }.freeze

    def list_tunes(tunebook_id, sort_by:, direction:, page:, per_page:)
      order_sql = ORDER_CLAUSES.fetch([ sort_by, direction ])
      scope = TuneRecord.where(tunebook_id: tunebook_id)
      total_count = scope.count
      total_pages = total_count.zero? ? 1 : (total_count.to_f / per_page).ceil
      current_page = page.clamp(1, total_pages)

      records = scope
        .order(Arel.sql(order_sql))
        .offset((current_page - 1) * per_page)
        .limit(per_page)

      Music::Ports::TunebookRepository::Page.new(
        tunes: records.map { |t| tune_to_domain(t) },
        total_count: total_count,
        page: current_page,
        per_page: per_page,
        total_pages: total_pages
      )
    end

    def remove_tune(tunebook_id, tune_id)
      deleted_count = TuneRecord.where(tunebook_id: tunebook_id, id: tune_id).delete_all
      deleted_count > 0
    end

    def update_tune(tunebook_id, tune)
      raise Music::ContractError, "Expected a Music::Tune" unless tune.is_a?(Music::Tune)

      tune_record = TuneRecord.find_by!(tunebook_id: tunebook_id, id: tune.id)
      tune_record.update!(
        title: tune.title,
        key_tonic: tune.key_tonic,
        key_mode: tune.key_mode,
        tune_type: tune.tune_type,
        beats_per_bar: tune.beats_per_bar,
        beat_unit: tune.beat_unit,
        length: tune.length,
        dots: tune.dots
      )
      tune_to_domain(tune_record)
    rescue ActiveRecord::RecordNotUnique
      raise Music::ContractError, "Invariant violated: Tunebook.tunes->isUnique(t | t.title)"
    end

    private

    def to_domain(record)
      tunes = record.tunes.map { |t| tune_to_domain(t) }
      Music::Tunebook.new(id: record.id, owner_id: record.musician_id, tunes: tunes)
    end

    def tune_to_domain(t)
      Music::Tune.new(
        id: t.id,
        title: t.title,
        key_tonic: t.key_tonic,
        key_mode: t.key_mode,
        tune_type: t.tune_type,
        beats_per_bar: t.beats_per_bar,
        beat_unit: t.beat_unit,
        length: t.length,
        dots: t.dots,
        last_practised: t.last_practised,
        confidence: t.confidence
      )
    end
  end
end
