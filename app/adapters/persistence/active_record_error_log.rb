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
  class ActiveRecordErrorLog < Administration::Ports::ErrorLog
    # Several web and job processes record Errors at once, so the count goes up in the database.
    INCREMENT_TALLY = Arel.sql(<<~SQL.squish)
      count = error_tallies.count + 1,
      last_occurred_at = MAX(error_tallies.last_occurred_at, excluded.last_occurred_at)
    SQL

    def record(origin:, step:, occurred_at:, summary:, description:, technical_detail:)
      report = Administration::ErrorReport.new(
        number: nil, origin:, step:, occurred_at:, summary:, description:, technical_detail:
      )

      ErrorReportRecord.transaction do
        ErrorTallyRecord.upsert(
          { origin:, week_start: Administration::Week.start_of(occurred_at), count: 1, last_occurred_at: occurred_at },
          unique_by: %i[origin week_start],
          on_duplicate: INCREMENT_TALLY
        )
        record = ErrorReportRecord.create!(
          origin: report.origin,
          step_use_case: report.step&.use_case,
          step_number: report.step&.number,
          occurred_at: report.occurred_at,
          summary: report.summary,
          description: report.description,
          technical_detail: report.technical_detail
        )
        report.with(number: record.id)
      end
    end

    def prune_reports(now:)
      ErrorReportRecord.where(occurred_at: ...oldest_kept(now)).delete_all
    end

    def tallies
      ErrorTallyRecord.all.map do |record|
        Administration::ErrorTally.new(
          origin: record.origin, week_start: record.week_start, count: record.count,
          last_occurred_at: record.last_occurred_at
        )
      end
    end

    def recent_reports(origin:, now:)
      ErrorReportRecord.where(origin:, occurred_at: oldest_kept(now)..)
        .order(occurred_at: :desc, id: :desc)
        .map { |record| to_domain(record) }
    end

    def report_numbered(number)
      record = ErrorReportRecord.find_by(id: number)
      record && to_domain(record)
    end

    private

    # The start of the previous week (R6).
    def oldest_kept(now)
      Administration::Week.start_of(now) - Administration::Week::LENGTH
    end

    def to_domain(record)
      step = record.step_use_case && Administration::UseCaseStep.new(use_case: record.step_use_case, number: record.step_number)
      Administration::ErrorReport.new(
        number: record.id, origin: record.origin, step:, occurred_at: record.occurred_at.utc,
        summary: record.summary, description: record.description, technical_detail: record.technical_detail
      )
    end
  end
end
