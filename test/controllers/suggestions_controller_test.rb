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

class SuggestionsControllerTest < ActionDispatch::IntegrationTest
  def sign_up_and_add_tune(username:, title:, last_practised: nil, confidence: nil)
    post registrations_path, params: {
      username: username,
      password: "secret123",
      password_confirmation: "secret123"
    }
    musician = Web::Container.musician_repository.find_by_username(username)
    Web::Container.tunebook_repository.add_tune(
      musician.tunebook.id,
      Music::Tune.new(title: title, last_practised: last_practised, confidence: confidence)
    )
  end

  test "renders practice-shortcuts Stimulus controller and supporting confidence labels on buttons" do
    sign_up_and_add_tune(username: "fiddler", title: "The Kesh Jig")

    get suggestion_path
    assert_response :success

    assert_select "section[data-controller='practice-shortcuts'][data-action='keydown@window->practice-shortcuts#handleKeydown']"
    assert_select "button[data-practice-shortcuts-target='action'][data-shortcut='Space'][aria-keyshortcuts='Space']", text: "Record Practice Complete"
    assert_select "button[data-practice-shortcuts-target='action'][data-shortcut='1'][aria-keyshortcuts='1']", text: "Confidence 1 — Still needs work"
    assert_select "button[data-practice-shortcuts-target='action'][data-shortcut='2'][aria-keyshortcuts='2']", text: "Confidence 2 — Went OK"
    assert_select "button[data-practice-shortcuts-target='action'][data-shortcut='3'][aria-keyshortcuts='3']", text: "Confidence 3 — Nailed it!"
    assert_select "button[data-shortcut='s']", count: 0
    assert_select "[data-testid='practice-history']", count: 0
  end

  test "renders Skip button with 's' shortcut when Tunebook has more than one Tune" do
    sign_up_and_add_tune(username: "skipper", title: "The Kesh Jig")
    musician = Web::Container.musician_repository.find_by_username("skipper")
    Web::Container.tunebook_repository.add_tune(musician.tunebook.id, Music::Tune.new(title: "Cooley's"))

    get suggestion_path
    assert_response :success

    assert_select "button[data-practice-shortcuts-target='action'][data-shortcut='s'][aria-keyshortcuts='s']", text: "Skip"
  end

  test "displays Last practised date without Confidence when only Last Practised is recorded" do
    sign_up_and_add_tune(username: "fluter", title: "Cooley's", last_practised: "2026-12-09T18:30:00Z")

    get suggestion_path
    assert_response :success

    assert_select "[data-testid='practice-history']" do |elements|
      text = elements.first.text.squish
      assert_equal "Last practised on 2026-12-09", text
    end
  end

  test "displays Last practised date and Confidence when both are recorded" do
    sign_up_and_add_tune(username: "piper", title: "Drowsy Maggie", last_practised: "2026-12-09T18:30:00Z", confidence: 2)

    get suggestion_path
    assert_response :success

    assert_select "[data-testid='practice-history']" do |elements|
      text = elements.first.text.squish
      assert_equal "Last practised on 2026-12-09 — Confidence: 2 (Went OK)", text
    end
  end

  test "escapes the Tune's Title exactly once in the page title" do
    sign_up_and_add_tune(username: "whistler", title: "She Hasn't <The> Thing & More")

    get suggestion_path
    assert_response :success

    assert_select "title", text: "She Hasn't <The> Thing & More – SessionReady"
    assert_no_match(/<The>/, response.body)
  end
end
