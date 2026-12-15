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
require "support/failure_injection"

# Every Musician owns exactly one Tunebook from registering until deleting their account: registration
# (UC01) and deletion (UC12) each change both in one unit of work, so a failure part-way changes neither.
class AccountUnitOfWorkTest < ActiveSupport::TestCase
  include FailureInjection

  class Boom < StandardError; end

  setup do
    @tunebooks = Web::Container.tunebook_repository
    @musicians = Web::Container.musician_repository
    @holdings = Music::TunebookHoldings.new(tunebook_repository: @tunebooks)
    @sign_ins = Web::Container.new(session: {}).sign_in_repository
  end

  def register
    Authentication::Contexts::RegisterMusicianContext.new(
      musician_repository: @musicians, sign_in_repository: @sign_ins,
      credential_manager: Web::Container.credential_manager, account_holdings: @holdings,
      unit_of_work: Web::Container.unit_of_work
    ).call(username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123")
  end

  def delete_account
    Authentication::Contexts::DeleteAccountContext.new(
      sign_in_repository: @sign_ins, musician_repository: @musicians, account_holdings: @holdings,
      unit_of_work: Web::Container.unit_of_work
    ).call
  end

  def sign_in_elsewhere(musician)
    Web::Container.new(session: {}).sign_in_repository.save(Authentication::SignIn.new(musician:))
  end

  test "registering creates the Musician and their empty Tunebook together" do
    musician = register.musician

    assert @tunebooks.owned_by(musician).empty?
  end

  test "if the Tunebook cannot be created, the Musician is not created either" do
    failing(@tunebooks, :create_for_owner, Boom.new("tunebook store unwritable")) do
      assert_raises(Boom) { register }
    end

    assert_not @musicians.exists_with_username?("fiddler")
    assert_equal 0, Persistence::TunebookRecord.count
  end

  test "deleting an account ends the Musician's SignIns on every device, and nobody else's" do
    musician = register.musician
    sign_in_elsewhere(musician)
    piper = @musicians.save(Authentication::Musician.new(username: "piper", credentials: "digest"))
    unrelated = sign_in_elsewhere(piper)

    delete_account

    assert_equal [ unrelated.id ], Persistence::SignInRecord.pluck(:id)
    assert_nil @sign_ins.current
    assert_not @musicians.exists_with_username?("fiddler")
    assert_equal 0, Persistence::TunebookRecord.count
  end

  test "if the Musician cannot be deleted, their Tunebook and every SignIn are kept" do
    musician = register.musician
    sign_in_elsewhere(musician)
    @tunebooks.add_tune(@tunebooks.owned_by(musician).id, Music::Tune.new(title: "The Kesh Jig"))

    failing(@musicians, :delete, Boom.new("musician store unwritable")) do
      assert_raises(Boom) { delete_account }
    end

    assert_equal [ "The Kesh Jig" ], @tunebooks.owned_by(musician).tunes.map(&:title)
    assert @musicians.exists_with_username?("fiddler")
    assert_equal 2, Persistence::SignInRecord.count
    assert_not_nil @sign_ins.current
  end
end
