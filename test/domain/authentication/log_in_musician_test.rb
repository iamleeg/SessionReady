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
    class LogInMusicianContextTest < ActiveSupport::TestCase
      class InMemoryMusicianRepository < Authentication::Ports::MusicianRepository
        def initialize(musicians = [])
          @records = musicians.index_by(&:id)
        end

        def find_by_username(username)
          @records.values.find { |m| m.username == username }
        end

        def find_by_id(id)
          @records[id]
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

        def count
          @records.size
        end
      end

      class FakeCredentialManager < Authentication::Ports::CredentialManager
        def verify_credentials(raw_credentials, digest)
          digest == "hashed:#{raw_credentials}"
        end
      end

      setup do
        @musician_with_tunes = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hashed:secret123",
          tunebook: Music::Tunebook.new(id: 1, tunes: [ Music::Tune.new(id: 1, title: "The Kesh Jig") ])
        )
        @musician_empty_tunebook = Authentication::Musician.new(
          id: 2,
          username: "piper",
          credentials: "hashed:secret456",
          tunebook: Music::Tunebook.new(id: 2, tunes: [])
        )
        @musician_repo = InMemoryMusicianRepository.new([ @musician_with_tunes, @musician_empty_tunebook ])
        @sign_in_repo = InMemorySignInRepository.new
        @credential_manager = FakeCredentialManager.new
        @context = Authentication::Contexts::LogInMusicianContext.new(
          musician_repository: @musician_repo,
          sign_in_repository: @sign_in_repo,
          credential_manager: @credential_manager
        )
      end

      test "basic flow signs in Musician with Tunes, creates SignIn, and directs to Suggestion" do
        result = @context.call(username: "fiddler", credentials: "secret123")

        assert result.success?
        assert_nil result.error_code
        assert_equal :show_suggestion, result.next_action
        assert_instance_of Authentication::SignIn, result.sign_in
        assert_not_nil result.sign_in.id
        assert_equal "fiddler", result.musician.username
        assert_equal 1, @sign_in_repo.count
      end

      test "alternative flow A2 signs in Musician with empty Tunebook and directs to Tunebook" do
        result = @context.call(username: "piper", credentials: "secret456")

        assert result.success?
        assert_equal :show_tunebook, result.next_action
        assert_equal "piper", result.musician.username
        assert result.musician.tunebook.empty?
        assert_equal 1, @sign_in_repo.count
      end

      test "alternative flow A1 rejects invalid username, wrong password, or blank input" do
        [
          [ "fiddler", "wrongpassword" ],
          [ "unknown", "secret123" ],
          [ "", "secret123" ],
          [ "fiddler", "" ],
          [ nil, nil ]
        ].each do |username, credentials|
          result = @context.call(username: username, credentials: credentials)

          assert_not result.success?, "Expected failure for username=#{username.inspect}"
          assert_equal :invalid_credentials, result.error_code
          assert_nil result.sign_in
          assert_nil result.next_action
        end

        assert_equal 0, @sign_in_repo.count
      end

      test "enforces UC02 OCL postcondition when a broken SignInRepository returns an unpersisted SignIn" do
        broken_sign_in_repo = Class.new(InMemorySignInRepository) do
          def save(sign_in)
            Authentication::SignIn.new(id: nil, musician: sign_in.musician)
          end
        end.new

        context = Authentication::Contexts::LogInMusicianContext.new(
          musician_repository: @musician_repo,
          sign_in_repository: broken_sign_in_repo,
          credential_manager: @credential_manager
        )

        assert_raises(Authentication::ContractError) do
          context.call(username: "fiddler", credentials: "secret123")
        end
      end
    end
  end
end
