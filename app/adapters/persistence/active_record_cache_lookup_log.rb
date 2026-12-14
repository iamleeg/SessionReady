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
  class ActiveRecordCacheLookupLog < Administration::Ports::CacheLookupLog
    # Several web and job processes look Tunes up at once, so the count goes up in the database: one
    # write per lookup.
    INCREMENT = {
      Administration::LookupOutcome::HIT => Arel.sql("hits = cache_lookup_tallies.hits + 1"),
      Administration::LookupOutcome::MISS => Arel.sql("misses = cache_lookup_tallies.misses + 1")
    }.freeze

    def record_lookup(outcome:, occurred_at:)
      raise Administration::ContractError, "Precondition violated: outcome is a LookupOutcome" unless Administration::LookupOutcome.valid?(outcome)

      hit = outcome == Administration::LookupOutcome::HIT
      CacheLookupTallyRecord.upsert(
        { week_start: Administration::Week.start_of(occurred_at), hits: hit ? 1 : 0, misses: hit ? 0 : 1 },
        unique_by: :week_start,
        on_duplicate: INCREMENT.fetch(outcome)
      )
    end

    def tallies
      CacheLookupTallyRecord.order(:week_start).map do |record|
        Administration::CacheLookupTally.new(week_start: record.week_start, hits: record.hits, misses: record.misses)
      end
    end
  end
end
