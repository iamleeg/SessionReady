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

module Authentication
  module Contexts
    class DeleteAccountContextTest < ActiveSupport::TestCase
      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        def initialize(tunebooks = [])
          @records = tunebooks.index_by(&:id)
        end

        def find_by_id(id)
          @records[id]
        end

        def delete(id)
          @records.delete(id)
        end
      end

      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize(musicians = [], tunebook_repo: nil)
          @records = musicians.index_by(&:id)
          @tunebook_repo = tunebook_repo
        end

        def exists_with_username?(username)
          @records.values.any? { |m| m.username == username }
        end

        def find_by_id(id)
          @records[id]
        end

        def delete(musician_id)
          musician = @records.delete(musician_id)
          @tunebook_repo&.delete(musician.tunebook.id) if musician&.tunebook
        end
      end

      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @records = {}
          @records[sign_in.id] = sign_in if sign_in
        end

        def current
          @records.values.last
        end

        def find_by_id(id)
          @records[id]
        end

        def delete(id = nil)
          id.nil? ? @records.clear : @records.delete(id)
        end
      end

      setup do
        @tunebook = Music::Tunebook.new(id: 10, tunes: [ Music::Tune.new(id: 1, title: "The Kesh Jig") ])
        @musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hashed:secret123",
          tunebook: @tunebook
        )
        @sign_in = Authentication::SignIn.new(id: "si-1", musician: @musician)
        @tunebook_repo = InMemoryTunebookRepository.new([ @tunebook ])
        @musician_repo = InMemoryMusicianRepository.new([ @musician ], tunebook_repo: @tunebook_repo)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: @musician_repo,
          tunebook_repository: @tunebook_repo
        )
      end

      test "basic flow deletes Musician, Tunebook, and ends SignIn" do
        result = @context.call

        assert result.success?
        assert_equal 1, result.deleted_musician_id
        assert_nil @musician_repo.find_by_id(1)
        assert_not @musician_repo.exists_with_username?("fiddler")
        assert_nil @tunebook_repo.find_by_id(10)
        assert_nil @sign_in_repo.current
        assert_nil @sign_in_repo.find_by_id("si-1")
      end

      test "enforces UC12 OCL precondition when no SignIn exists" do
        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          musician_repository: @musician_repo,
          tunebook_repository: @tunebook_repo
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
        end.new([ @musician ], tunebook_repo: @tunebook_repo)

        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: broken_musician_repo,
          tunebook_repository: @tunebook_repo
        )

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end

      test "enforces postcondition when Tunebook is not deleted" do
        broken_musician_repo = InMemoryMusicianRepository.new([ @musician ], tunebook_repo: nil)

        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: broken_musician_repo,
          tunebook_repository: @tunebook_repo
        )

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end

      test "enforces postcondition when SignIn is not removed" do
        broken_sign_in_repo = Class.new(InMemorySignInRepository) do
          def delete(_id = nil)
            # intentionally does not delete
          end
        end.new(@sign_in)

        context = Authentication::Contexts::DeleteAccountContext.new(
          sign_in_repository: broken_sign_in_repo,
          musician_repository: @musician_repo,
          tunebook_repository: @tunebook_repo
        )

        assert_raises(Authentication::ContractError) do
          context.call
        end
      end
    end
  end
end
