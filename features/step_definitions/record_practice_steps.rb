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

Given("my Tunebook contains a Tune titled {string} with Confidence {int}") do |title, confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  Web::Container.tunebook_repository.add_tune(
    Web::Container.tunebook_repository.owned_by(musician).id,
    Music::Tune.new(title: title, confidence: confidence)
  )
end

When("I record practice complete without a Confidence") do
  @last_practised_title = find("[data-testid='suggested-tune-title']").text.strip
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  @previous_confidence = Web::Container.tunebook_repository.owned_by(musician).tunes.find { |t| t.title == @last_practised_title }&.confidence
  click_button "Record Practice Complete"
end

When("I record practice complete with Confidence {int}") do |confidence|
  @last_practised_title = find("[data-testid='suggested-tune-title']").text.strip
  click_button "Confidence #{confidence}"
end

Then("the previously suggested Tune should have Last Practised recorded and Confidence unchanged") do
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = Web::Container.tunebook_repository.owned_by(musician).tunes.find { |t| t.title == @last_practised_title }
  assert_not_nil tune, "Expected Tune '#{@last_practised_title}' in Tunebook"
  assert_not_nil tune.last_practised, "Expected Last Practised to be recorded for '#{@last_practised_title}'"
  if @previous_confidence.nil?
    assert_nil tune.confidence, "Expected Confidence to remain nil"
  else
    assert_equal @previous_confidence, tune.confidence, "Expected Confidence to remain #{@previous_confidence}"
  end
end

Then("the previously suggested Tune should have Last Practised recorded and Confidence {int}") do |confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = Web::Container.tunebook_repository.owned_by(musician).tunes.find { |t| t.title == @last_practised_title }
  assert_not_nil tune, "Expected Tune '#{@last_practised_title}' in Tunebook"
  assert_not_nil tune.last_practised, "Expected Last Practised to be recorded for '#{@last_practised_title}'"
  assert_equal confidence, tune.confidence, "Expected Confidence to be #{confidence}"
end

Then("{string} should have Last Practised recorded and Confidence {int}") do |title, confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = Web::Container.tunebook_repository.owned_by(musician).tunes.find { |t| t.title == title }
  assert_not_nil tune, "Expected Tune '#{title}' in Tunebook"
  assert_not_nil tune.last_practised, "Expected Last Practised to be recorded for '#{title}'"
  assert_equal confidence, tune.confidence, "Expected Confidence to be #{confidence}"
end

Then("I should see a Suggestion for a different Tune") do
  assert_equal suggestion_path, current_path
  current_title = find("[data-testid='suggested-tune-title']").text.strip
  assert_not_equal @last_practised_title, current_title,
                   "Expected a different Tune to be suggested after practising '#{@last_practised_title}'"
end
