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

    # Bulk-populates the cache from the weekly adactio/TheSession-data tunes.json dump.
    # Each row in tunes.json is a setting: { tune_id, setting_id, name, type, meter, mode, abc }.
    def bulk_import_dump(rows)
      now = Time.current
      tunes_by_id = {}
      setting_rows = []

      rows.each do |row|
        tune_id = (row["tune_id"] || row[:tune_id]).to_i
        setting_id = (row["setting_id"] || row[:setting_id]).to_i
        name = (row["name"] || row[:name]).to_s.strip
        abc = (row["abc"] || row[:abc]).to_s.strip
        next if tune_id <= 0 || setting_id <= 0 || name.empty? || abc.empty?

        tunes_by_id[tune_id] ||= {
          tune_id: tune_id,
          name: name,
          tune_type: (row["type"] || row[:type]).to_s.strip.presence,
          created_at: now,
          updated_at: now
        }

        setting_rows << {
          setting_id: setting_id,
          tune_id: tune_id,
          key: (row["mode"] || row[:mode] || row["key"] || row[:key]).to_s.strip.presence,
          meter: (row["meter"] || row[:meter]).to_s.strip.presence,
          abc: abc,
          created_at: now,
          updated_at: now
        }
      end

      ActiveRecord::Base.transaction do
        tunes_by_id.values.each_slice(1000) do |batch|
          TheSessionTuneRecord.upsert_all(batch, unique_by: :tune_id)
        end
        setting_rows.each_slice(1000) do |batch|
          TheSessionSettingRecord.upsert_all(batch, unique_by: :setting_id)
        end
      end

      { tunes: tunes_by_id.size, settings: setting_rows.size }
    end
  end
end
