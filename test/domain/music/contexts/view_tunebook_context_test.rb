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

require "test_helper"
require "support/owned_tunebooks"

module Music
  module Contexts
    class ViewTunebookContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @current = sign_in
        end

        def create_for(musician)
          @current = Authentication::SignIn.new(id: 1, musician: musician)
        end

        def current
          @current
        end

        def clear
          @current = nil
        end
      end

      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        include OwnedTunebooks

        attr_reader :last_query

        def initialize(tunes = [])
          @tunes = tunes
        end

        def list_tunes(tunebook_id, sort_by:, direction:, page:, per_page:)
          @last_query = { tunebook_id: tunebook_id, sort_by: sort_by, direction: direction, page: page, per_page: per_page }
          total = @tunes.size
          total_pages = total.zero? ? 1 : (total.to_f / per_page).ceil
          current_page = page.clamp(1, total_pages)
          slice = @tunes[((current_page - 1) * per_page), per_page] || []
          Music::Ports::TunebookRepository::Page.new(
            tunes: slice,
            total_count: total,
            page: current_page,
            per_page: per_page,
            total_pages: total_pages
          )
        end
      end

      test "enforces UC09 OCL precondition that Musician must be signed in" do
        context = ViewTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: InMemoryTunebookRepository.new
        )

        assert_raises(Music::ContractError) { context.call }
      end

      test "enforces OCL precondition page >= 1 and perPage > 0" do
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        sign_in = Authentication::SignIn.new(id: 10, musician: musician)
        context = ViewTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          tunebook_repository: InMemoryTunebookRepository.new.tap { |r| r.own(musician) }
        )

        assert_raises(Music::ContractError) { context.call(page: 0) }
        assert_raises(Music::ContractError) { context.call(per_page: 0) }
      end

      test "returns empty_tunebook for alternative flow A1 when Tunebook has no Tunes" do
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        sign_in = Authentication::SignIn.new(id: 10, musician: musician)
        context = ViewTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          tunebook_repository: InMemoryTunebookRepository.new([]).tap { |r| r.own(musician) }
        )

        result = context.call

        assert result.empty_tunebook?
        refute result.success?
        assert_equal [], result.tunes
        assert_equal "last_practised", result.sort_by
        assert_equal "asc", result.direction
        assert_equal 100, result.per_page
      end

      test "defaults to sorting by last_practised asc with 100 per page and falls back on invalid sort params" do
        tunes = [ Music::Tune.new(id: 1, title: "The Kesh Jig") ]
        musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        sign_in = Authentication::SignIn.new(id: 10, musician: musician)
        repo = InMemoryTunebookRepository.new(tunes)
        repo.own(musician, Music::Tunebook.new(id: 5, tunes: tunes))
        context = ViewTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(sign_in),
          tunebook_repository: repo
        )

        result = context.call(sort_by: "bogus", direction: "sideways")

        assert result.success?
        assert_equal "last_practised", result.sort_by
        assert_equal "asc", result.direction
        assert_equal 100, repo.last_query[:per_page]
      end
    end
  end
end
