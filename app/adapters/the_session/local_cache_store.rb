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

module TheSession
  class LocalCacheStore
    def find_tune(tune_id)
      tune = TheSessionTuneRecord.find_by(tune_id: tune_id)
      return nil unless tune

      settings = TheSessionSettingRecord.where(tune_id: tune_id).order(:setting_id).map do |s|
        Music::Ports::TheSessionCatalog::SettingEntry.new(
          setting_id: s.setting_id,
          key: s.key,
          meter: s.meter,
          abc: s.abc
        )
      end
      return nil if settings.empty?

      Music::Ports::TheSessionCatalog::TuneEntry.new(
        tune_id: tune.tune_id,
        name: tune.name,
        tune_type: tune.tune_type,
        settings: settings
      )
    end

    def upsert_tune(tune_id:, name:, tune_type:, settings:)
      now = Time.current
      ActiveRecord::Base.transaction do
        TheSessionTuneRecord.upsert(
          { tune_id: tune_id, name: name, tune_type: tune_type, created_at: now, updated_at: now },
          unique_by: :tune_id
        )

        setting_rows = settings.map do |s|
          {
            setting_id: s[:setting_id] || s["setting_id"],
            tune_id: tune_id,
            key: s[:key] || s["key"],
            meter: s[:meter] || s["meter"],
            abc: s[:abc] || s["abc"],
            created_at: now,
            updated_at: now
          }
        end

        TheSessionSettingRecord.upsert_all(setting_rows, unique_by: :setting_id) unless setting_rows.empty?
      end
    end

    IMPORT_BATCH_SIZE = 500

    # Bulk-populates the cache from the weekly adactio/TheSession-data tunes.json dump.
    # Each row in tunes.json is a setting: { tune_id, setting_id, name, type, meter, mode, abc }.
    # Accepts any Enumerable (including a lazy streaming Enumerator) and flushes in bounded
    # batches so memory usage stays constant regardless of dump size.
    def bulk_import_dump(rows, batch_size: IMPORT_BATCH_SIZE)
      now = Time.current
      seen_tune_ids = {}
      tune_batch = []
      setting_batch = []
      settings_count = 0

      rows.each do |row|
        tune_id = (row["tune_id"] || row[:tune_id]).to_i
        setting_id = (row["setting_id"] || row[:setting_id]).to_i
        name = (row["name"] || row[:name]).to_s.strip
        abc = (row["abc"] || row[:abc]).to_s.strip
        next if tune_id <= 0 || setting_id <= 0 || name.empty? || abc.empty?

        unless seen_tune_ids.key?(tune_id)
          seen_tune_ids[tune_id] = true
          tune_batch << {
            tune_id: tune_id,
            name: name,
            tune_type: (row["type"] || row[:type]).to_s.strip.presence,
            created_at: now,
            updated_at: now
          }
        end

        setting_batch << {
          setting_id: setting_id,
          tune_id: tune_id,
          key: (row["mode"] || row[:mode] || row["key"] || row[:key]).to_s.strip.presence,
          meter: (row["meter"] || row[:meter]).to_s.strip.presence,
          abc: abc,
          created_at: now,
          updated_at: now
        }
        settings_count += 1

        flush_import_batch(tune_batch, setting_batch) if setting_batch.size >= batch_size
      end

      flush_import_batch(tune_batch, setting_batch)

      { tunes: seen_tune_ids.size, settings: settings_count }
    end

    private

    def flush_import_batch(tune_batch, setting_batch)
      return if tune_batch.empty? && setting_batch.empty?

      ActiveRecord::Base.transaction do
        TheSessionTuneRecord.upsert_all(tune_batch, unique_by: :tune_id) unless tune_batch.empty?
        TheSessionSettingRecord.upsert_all(setting_batch, unique_by: :setting_id) unless setting_batch.empty?
      end

      tune_batch.clear
      setting_batch.clear
    end
  end
end
