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
require "support/immediate_unit_of_work"

module Authentication
  module Contexts
    class DeleteAccountContextTest < ActiveSupport::TestCase
      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize(musicians = [])
          @records = musicians.index_by(&:id)
        end

        def exists_with_username?(username)
          @records.values.any? { |m| m.username == username }
        end

        def find_by_id(id)
          @records[id]
        end

        def delete(musician_id)
          @records.delete(musician_id)
        end
      end

      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(*sign_ins)
          @records = sign_ins.compact.index_by(&:id)
        end

        def current
          @records.values.last
        end

        def find_by_id(id)
          @records[id]
        end

        def delete(id)
          @records.delete(id)
        end

        def delete_others(sign_in)
          @records.reject! { |id, other| id != sign_in.id && other.musician.id == sign_in.musician.id }
        end
      end

      setup do
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hashed:secret123")
        @sign_in = Authentication::SignIn.new(id: "si-1", musician: @musician)
        @tunebook_repo = OwnedTunebookRepository.new
        @unit_of_work = ImmediateUnitOfWork.new
        @tunebook_repo.own(@musician, Music::Tunebook.new(id: 10, tunes: [ Music::Tune.new(id: 1, title: "The Kesh Jig") ]))
        @account_holdings = Music::TunebookHoldings.new(tunebook_repository: @tunebook_repo)
        @musician_repo = InMemoryMusicianRepository.new([ @musician ])
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: @musician_repo,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        )
      end

      test "basic flow deletes Musician, Tunebook, and ends SignIn" do
        result = @context.call

        assert result.success?
        assert_equal 1, result.deleted_musician_id
        assert_nil @musician_repo.find_by_id(1)
        assert_not @musician_repo.exists_with_username?("fiddler")
        assert_nil @tunebook_repo.find_for_owner(1)
        assert_equal 1, @unit_of_work.count, "the Musician and their Tunebook are deleted in one unit of work"
        assert_nil @sign_in_repo.current
        assert_nil @sign_in_repo.find_by_id("si-1")
      end

      test "ends the Musician's SignIns on other devices too" do
        elsewhere = Authentication::SignIn.new(id: "si-0", musician: @musician)
        sign_ins = InMemorySignInRepository.new(elsewhere, @sign_in)

        Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: sign_ins,
          musician_repository: @musician_repo,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        ).call

        assert_nil sign_ins.find_by_id("si-0")
        assert_nil sign_ins.find_by_id("si-1")
      end

      test "enforces UC12 OCL precondition when no SignIn exists" do
        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          musician_repository: @musician_repo,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        )

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end

      test "enforces postcondition when Musician is not deleted" do
        broken_musician_repo = Class.new(InMemoryMusicianRepository) do
          def delete(_musician_id)
            # intentionally does not delete
          end
        end.new([ @musician ])

        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: broken_musician_repo,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        )

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end

      test "enforces the AccountHoldings postcondition when the Tunebook is not deleted" do
        broken_tunebooks = Class.new(OwnedTunebookRepository) do
          def delete_for_owner(_musician_id)
            # intentionally does not delete
          end
        end.new
        broken_tunebooks.own(@musician)

        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: @musician_repo,
          account_holdings: Music::TunebookHoldings.new(tunebook_repository: broken_tunebooks),
          unit_of_work: @unit_of_work
        )

        assert_raises(Music::ContractError) do
          context.call
        end
      end

      test "enforces postcondition when SignIn is not removed" do
        broken_sign_in_repo = Class.new(InMemorySignInRepository) do
          def delete(_id)
            # intentionally does not delete
          end
        end.new(@sign_in)

        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: broken_sign_in_repo,
          musician_repository: @musician_repo,
          account_holdings: @account_holdings,
          unit_of_work: @unit_of_work
        )

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end
    end
  end
end
