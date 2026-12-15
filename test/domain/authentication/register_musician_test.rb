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
    class RegisterMusicianContextTest < ActiveSupport::TestCase
      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize
          @records = {}
          @next_id = 1
        end

        def exists_with_username?(username)
          @records.values.any? { |m| m.username == username }
        end

        def find_by_username(username)
          @records.values.find { |m| m.username == username }
        end

        def find_by_id(id)
          @records[id]
        end

        def save(musician)
          id = @next_id
          @next_id += 1
          saved = Authentication::Musician.new(
            id: id,
            username: musician.username,
            credentials: musician.credentials
          )
          @records[id] = saved
        end

        def count
          @records.size
        end
      end

      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize
          @records = {}
          @next_id = 1
        end

        def save(sign_in)
          id = @next_id
          @next_id += 1
          saved = Authentication::SignIn.new(id: id, musician: sign_in.musician)
          @records[id] = saved
        end

        def find_by_id(id)
          @records[id]
        end

        def current
          @records.values.last
        end

        def delete(id)
          @records.delete(id)
        end

        def count
          @records.size
        end
      end

      class FakeCredentialManager < Authentication::Ports::CredentialManager
        def hash_credentials(raw_credentials)
          "hashed:#{raw_credentials}"
        end

        def verify_credentials(raw_credentials, digest)
          digest == "hashed:#{raw_credentials}"
        end
      end

      setup do
        @musician_repo = InMemoryMusicianRepository.new
        @sign_in_repo = InMemorySignInRepository.new
        @credential_manager = FakeCredentialManager.new
        @tunebooks = OwnedTunebookRepository.new
        @unit_of_work = ImmediateUnitOfWork.new
        @context = Authentication::Contexts::RegisterMusicianContext.new(
          musician_repository: @musician_repo,
          sign_in_repository: @sign_in_repo,
          credential_manager: @credential_manager,
          account_holdings: Music::TunebookHoldings.new(tunebook_repository: @tunebooks),
          unit_of_work: @unit_of_work
        )
      end

      test "basic flow creates a Musician with hashed credentials, empty Tunebook, and a new SignIn" do
        result = @context.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")

        assert result.success?
        assert_nil result.error_code
        assert_instance_of Authentication::SignIn, result.sign_in
        assert_not_nil result.sign_in.id
        assert_equal "fiddler", result.musician.username
        assert_equal "hashed:secret123", result.musician.credentials
        assert @tunebooks.find_for_owner(result.musician.id).empty?
        assert_equal 1, @unit_of_work.count, "the Musician and their Tunebook are created in one unit of work"
        assert_equal 1, @musician_repo.count
        assert_equal 1, @sign_in_repo.count
      end

      test "alternative flow A1 rejects an already taken username" do
        @context.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")

        result = @context.call(username: "fiddler", credentials: "othersecret", credentials_confirmation: "othersecret")

        assert_not result.success?
        assert_equal :username_taken, result.error_code
        assert_match(/already taken/i, result.error_message)
        assert_nil result.sign_in
        assert_equal 1, @musician_repo.count
        assert_equal 1, @sign_in_repo.count
      end

      test "alternative flow A2 rejects missing username or missing credentials" do
        [
          [ "", "secret123", "secret123" ],
          [ "   ", "secret123", "secret123" ],
          [ "fiddler", "", "" ],
          [ "", "", "" ],
          [ nil, nil, nil ]
        ].each do |username, credentials, confirmation|
          result = @context.call(username: username, credentials: credentials, credentials_confirmation: confirmation)

          assert_not result.success?, "Expected failure for username=#{username.inspect}, credentials=#{credentials.inspect}"
          assert_equal :missing_input, result.error_code
          assert_nil result.sign_in
        end

        assert_equal 0, @musician_repo.count
        assert_equal 0, @sign_in_repo.count
      end

      test "alternative flow A3 rejects mismatched password confirmation" do
        result = @context.call(
          username: "fiddler",
          credentials: "secret123",
          credentials_confirmation: "different123"
        )

        assert_not result.success?
        assert_equal :credentials_mismatch, result.error_code
        assert_match(/do not match/i, result.error_message)
        assert_nil result.sign_in
        assert_equal 0, @musician_repo.count
        assert_equal 0, @sign_in_repo.count
      end

      test "enforces OCL postcondition contract when a broken repository disables Shortcuts for a new Musician" do
        broken_musician_repo = Class.new(InMemoryMusicianRepository) do
          def save(musician)
            Authentication::Musician.new(
              id: 99, username: musician.username, credentials: musician.credentials, shortcuts_enabled: false
            )
          end
        end.new

        context = Authentication::Contexts::RegisterMusicianContext.new(
          musician_repository: broken_musician_repo,
          sign_in_repository: @sign_in_repo,
          credential_manager: @credential_manager,
          account_holdings: Music::TunebookHoldings.new(tunebook_repository: @tunebooks),
          unit_of_work: @unit_of_work
        )

        assert_raises(Authentication::ContractError) do
          context.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")
        end
      end

      test "enforces OCL postcondition contract when a broken repository makes a new Musician an Administrator" do
        broken_musician_repo = Class.new(InMemoryMusicianRepository) do
          def save(musician)
            Authentication::Musician.new(
              id: 99, username: musician.username, credentials: musician.credentials, administrator: true
            )
          end
        end.new

        context = Authentication::Contexts::RegisterMusicianContext.new(
          musician_repository: broken_musician_repo,
          sign_in_repository: @sign_in_repo,
          credential_manager: @credential_manager,
          account_holdings: Music::TunebookHoldings.new(tunebook_repository: @tunebooks),
          unit_of_work: @unit_of_work
        )

        error = assert_raises(Authentication::ContractError) do
          context.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")
        end
        assert_match(/Administrator/, error.message)
      end

      test "enforces the AccountHoldings postcondition when a broken Tunebook repository provisions a non-empty Tunebook" do
        broken_tunebooks = Class.new(OwnedTunebookRepository) do
          def create_for_owner(musician_id)
            own(Struct.new(:id).new(musician_id), Music::Tunebook.new(tunes: [ Music::Tune.new(title: "Cooley's") ]))
          end
        end.new

        context = Authentication::Contexts::RegisterMusicianContext.new(
          musician_repository: @musician_repo,
          sign_in_repository: @sign_in_repo,
          credential_manager: @credential_manager,
          account_holdings: Music::TunebookHoldings.new(tunebook_repository: broken_tunebooks),
          unit_of_work: @unit_of_work
        )

        assert_raises(Music::ContractError) do
          context.call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")
        end
      end
    end
  end
end
