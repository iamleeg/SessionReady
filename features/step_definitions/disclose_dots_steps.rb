When("I ask to see the Dots") do
  click_link_or_button "Show Dots"
end

When("I ask to see the rest of the Dots") do
  click_link_or_button "Show the Rest"
end

When("I ask to hide the Dots") do
  click_link_or_button "Hide Dots"
end

Then("I should see the first four bars {string}") do |expected_preview|
  dots_el = find("[data-testid='disclosed-dots']")
  assert_includes dots_el.text, expected_preview,
                  "Expected disclosed Dots to include '#{expected_preview}', got '#{dots_el.text}'"
end

Then("I should not yet see the rest of the Dots {string}") do |hidden_tail|
  dots_el = find("[data-testid='disclosed-dots']")
  assert_not_includes dots_el.text, hidden_tail,
                      "Expected remaining Dots '#{hidden_tail}' NOT to be disclosed after four-bar preview"
end

Then("I should see the full Dots including {string}") do |expected_tail|
  dots_el = find("[data-testid='disclosed-dots']")
  assert_includes dots_el.text, expected_tail,
                  "Expected full Dots to include '#{expected_tail}', got '#{dots_el.text}'"
end

Then("I should see disclosed Dots for the suggested Tune") do
  assert page.has_selector?("[data-testid='disclosed-dots']"),
         "Expected disclosed Dots to be displayed"
end

Then("no Dots should be disclosed on the new Suggestion") do
  assert_not page.has_selector?("[data-testid='disclosed-dots']"),
             "Expected Dots disclosure not to carry over to the next Suggestion"
end

Then("I should not be offered to see the Dots") do
  assert_not page.has_link?("Show Dots"), "Expected 'Show Dots' not to be offered when Tune has no Dots"
  assert_not page.has_button?("Show Dots"), "Expected 'Show Dots' not to be offered when Tune has no Dots"
end

Then("{string} should have Last Practiced recorded") do |title|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == title }
  assert_not_nil tune, "Expected Tune '#{title}' in Tunebook"
  assert_not_nil tune.last_practiced, "Expected Last Practiced to be recorded for '#{title}'"
end
