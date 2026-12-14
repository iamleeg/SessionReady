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
  class ActiveRecordMusicianRepository < Authentication::Ports::MusicianRepository
    def exists_with_username?(username)
      MusicianRecord.exists?(username: username)
    end

    def find_by_username(username)
      record = MusicianRecord.includes(tunebook: :tunes).find_by(username: username)
      record ? to_domain(record) : nil
    end

    def find_by_id(id)
      record = MusicianRecord.includes(tunebook: :tunes).find_by(id: id)
      record ? to_domain(record) : nil
    end

    def save(musician)
      raise Authentication::ContractError, "Expected an Authentication::Musician" unless musician.is_a?(Authentication::Musician)

      record = ActiveRecord::Base.transaction do
        # Never stores whether the Musician is an Administrator: that is decided outside SessionReady,
        # so every newly registered Musician is not one (UC01 postcondition).
        m = MusicianRecord.create!(
          username: musician.username,
          credential_digest: musician.credentials,
          dots_display_mode: musician.dots_display_mode,
          shortcuts_enabled: musician.shortcuts_enabled?
        )
        m.create_tunebook!
        m
      end

      to_domain(record)
    rescue ActiveRecord::RecordNotUnique
      raise Authentication::ContractError, "Invariant violated: Authentication::Musician.allInstances()->isUnique(m | m.username)"
    end

    def update_credentials(musician_id, new_credentials)
      unless new_credentials.is_a?(String) && !new_credentials.empty?
        raise Authentication::ContractError, "Invariant violated: Musician.credentials.size() > 0"
      end

      record = MusicianRecord.includes(tunebook: :tunes).find(musician_id)
      record.update!(credential_digest: new_credentials)
      to_domain(record)
    end

    def update_dots_display_mode(musician_id, mode)
      unless Authentication::DotsDisplayMode.valid?(mode)
        raise Authentication::ContractError, "Invariant violated: Musician.dotsDisplayMode must be a valid DotsDisplayMode"
      end

      record = MusicianRecord.includes(tunebook: :tunes).find(musician_id)
      record.update!(dots_display_mode: mode)
      to_domain(record)
    end

    def update_shortcuts_enabled(musician_id, enabled)
      unless [ true, false ].include?(enabled)
        raise Authentication::ContractError, "Invariant violated: Musician.shortcutsEnabled must be a Boolean"
      end

      record = MusicianRecord.includes(tunebook: :tunes).find(musician_id)
      record.update!(shortcuts_enabled: enabled)
      to_domain(record)
    end

    def delete(musician_id)
      record = MusicianRecord.find_by(id: musician_id)
      record&.destroy!
    end

    def count
      MusicianRecord.count
    end

    private

    def to_domain(record)
      tunes = (record.tunebook&.tunes || []).map do |t|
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
      tunebook = Music::Tunebook.new(id: record.tunebook&.id, tunes: tunes)
      Authentication::Musician.new(
        id: record.id,
        username: record.username,
        credentials: record.credential_digest,
        tunebook: tunebook,
        dots_display_mode: record.dots_display_mode,
        shortcuts_enabled: record.shortcuts_enabled,
        administrator: record.administrator
      )
    end
  end
end
