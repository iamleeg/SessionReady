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
    class RemoveTuneFromTunebookContextTest < ActiveSupport::TestCase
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

        attr_reader :removed

        def initialize
          @removed = []
        end

        def remove_tune(tunebook_id, tune_id)
          @removed << [ tunebook_id, tune_id ]
          true
        end
      end

      setup do
        @tune_a = Music::Tune.new(id: 1, title: "The Kesh Jig", last_practised: "2026-12-01T10:00:00Z", confidence: 2)
        @tune_b = Music::Tune.new(id: 2, title: "Cooley's")
        @tunebook = Music::Tunebook.new(id: 5, tunes: [ @tune_a, @tune_b ])
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @tunebook_repo = InMemoryTunebookRepository.new
        @tunebook = @tunebook_repo.own(@musician, @tunebook)
      end

      test "enforces precondition that Musician must be signed in" do
        context = RemoveTuneFromTunebookContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo
        )

        assert_raises(Music::ContractError) { context.call(tune_id: 1) }
      end

      test "enforces precondition that Tune must exist in the signed-in Musician's Tunebook" do
        context = RemoveTuneFromTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo
        )

        assert_raises(Music::ContractError) { context.call(tune_id: 999) }
      end

      test "removes the Tune from the Musician's Tunebook" do
        context = RemoveTuneFromTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo
        )

        result = context.call(tune_id: 1)

        assert result.success?
        assert_equal @tune_a, result.removed_tune
        assert_equal [ [ 5, 1 ] ], @tunebook_repo.removed
      end

      test "enforces postcondition when repository fails to delete the Tune" do
        broken_repo = Class.new(OwnedTunebookRepository) do
          def remove_tune(_tunebook_id, _tune_id)
            false
          end
        end.new
        broken_repo.own(@musician, @tunebook)

        context = RemoveTuneFromTunebookContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: broken_repo
        )

        assert_raises(Music::ContractError) { context.call(tune_id: 1) }
      end
    end
  end
end
