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
    class UpdateCredentialsContextTest < ActiveSupport::TestCase
      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize(musicians = [])
          @records = musicians.index_by(&:id)
        end

        def find_by_id(id)
          @records[id]
        end

        def update_credentials(musician_id, new_credentials)
          musician = @records.fetch(musician_id)
          updated = musician.with_credentials(new_credentials)
          @records[musician_id] = updated
        end
      end

      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        def initialize(sign_in = nil)
          @sign_in = sign_in
          @others_deleted_for = []
        end

        attr_reader :others_deleted_for

        def current
          @sign_in
        end

        def delete_others(sign_in)
          @others_deleted_for << sign_in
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
        @musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hashed:oldsecret123",
          tunebook: Music::Tunebook.new(id: 1, tunes: [])
        )
        @sign_in = Authentication::SignIn.new(id: "si-1", musician: @musician)
        @musician_repo = InMemoryMusicianRepository.new([ @musician ])
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @credential_manager = FakeCredentialManager.new
        @context = Authentication::Contexts::UpdateCredentialsContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: @musician_repo,
          credential_manager: @credential_manager
        )
      end

      test "basic flow replaces stored credentials and invalidates old credentials" do
        result = @context.call(
          current_credentials: "oldsecret123",
          new_credentials: "newsecret456",
          new_credentials_confirmation: "newsecret456"
        )

        assert result.success?
        assert_nil result.error_code
        assert_equal "hashed:newsecret456", result.musician.credentials
        assert @credential_manager.verify_credentials("newsecret456", result.musician.credentials)
        assert_not @credential_manager.verify_credentials("oldsecret123", result.musician.credentials)
        assert_equal "hashed:newsecret456", @musician_repo.find_by_id(1).credentials
        assert_equal [ @sign_in ], @sign_in_repo.others_deleted_for
      end

      test "alternative flow A1 rejects invalid current credentials without changing stored credentials" do
        result = @context.call(
          current_credentials: "wrongpass",
          new_credentials: "newsecret456",
          new_credentials_confirmation: "newsecret456"
        )

        assert_not result.success?
        assert_equal :invalid_current_credentials, result.error_code
        assert_empty @sign_in_repo.others_deleted_for
        assert_equal "hashed:oldsecret123", @musician_repo.find_by_id(1).credentials
      end

      test "alternative flow A3 rejects missing new credentials" do
        result = @context.call(
          current_credentials: "oldsecret123",
          new_credentials: "",
          new_credentials_confirmation: ""
        )

        assert_not result.success?
        assert_equal :missing_input, result.error_code
        assert_equal "hashed:oldsecret123", @musician_repo.find_by_id(1).credentials
      end

      test "alternative flow A3 rejects mismatched new credentials confirmation" do
        result = @context.call(
          current_credentials: "oldsecret123",
          new_credentials: "newsecret456",
          new_credentials_confirmation: "different789"
        )

        assert_not result.success?
        assert_equal :credentials_mismatch, result.error_code
        assert_equal "hashed:oldsecret123", @musician_repo.find_by_id(1).credentials
      end

      test "enforces UC14 OCL precondition when no SignIn exists" do
        context = Authentication::Contexts::UpdateCredentialsContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          musician_repository: @musician_repo,
          credential_manager: @credential_manager
        )

        assert_raises(Authentication::ContractError) do
          context.call(
            current_credentials: "oldsecret123",
            new_credentials: "newsecret456",
            new_credentials_confirmation: "newsecret456"
          )
        end
      end

      test "enforces UC14 postcondition when a broken SignInRepository ends the current SignIn too" do
        broken_repo = Class.new(InMemorySignInRepository) do
          def delete_others(_sign_in)
            @sign_in = nil
          end
        end.new(@sign_in)

        context = Authentication::Contexts::UpdateCredentialsContext.new(
          sign_in_repository: broken_repo,
          musician_repository: @musician_repo,
          credential_manager: @credential_manager
        )

        assert_raises(Authentication::ContractError) do
          context.call(
            current_credentials: "oldsecret123",
            new_credentials: "newsecret456",
            new_credentials_confirmation: "newsecret456"
          )
        end
      end

      test "enforces UC14 OCL postcondition when a broken repository fails to persist the new credentials" do
        broken_repo = Class.new(InMemoryMusicianRepository) do
          def update_credentials(musician_id, _new_credentials)
            @records.fetch(musician_id)
          end
        end.new([ @musician ])

        context = Authentication::Contexts::UpdateCredentialsContext.new(
          sign_in_repository: @sign_in_repo,
          musician_repository: broken_repo,
          credential_manager: @credential_manager
        )

        assert_raises(Authentication::ContractError) do
          context.call(
            current_credentials: "oldsecret123",
            new_credentials: "newsecret456",
            new_credentials_confirmation: "newsecret456"
          )
        end
      end
    end
  end
end
