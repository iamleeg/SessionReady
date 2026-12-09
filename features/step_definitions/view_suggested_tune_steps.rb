Given("my Tunebook contains {string} in {string} {string}, type {string}, time signature {int}\\/{int}, with Dots {string}") do |title, tonic, mode, tune_type, beats, unit, dots|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  Web::Container.tunebook_repository.add_tune(
    musician.tunebook.id,
    Music::Tune.new(
      title: title,
      key_tonic: tonic,
      key_mode: mode,
      tune_type: tune_type,
      beats_per_bar: beats,
      beat_unit: unit,
      dots: dots
    )
  )
end

When("I view the Suggested Tune") do
  visit suggestion_path
end

When("I visit the root page") do
  visit root_path
end

When("I view the Suggested Tune twice") do
  @suggested_titles = []
  2.times do
    visit suggestion_path
    @suggested_titles << find("[data-testid='suggested-tune-title']").text.strip
  end
end

Then("the Suggestion should display key {string} and meter {string}") do |key_label, meter_label|
  assert page.has_content?(key_label), "Expected Suggestion to display key '#{key_label}'"
  assert page.has_content?(meter_label), "Expected Suggestion to display meter '#{meter_label}'"
end

Then("the Suggestion should not display the Dots {string}") do |dots|
  assert_not page.has_content?(dots), "Expected Suggestion NOT to display Dots '#{dots}' unless UC08 is invoked"
end

Then("I should have been suggested both {string} and {string}") do |title1, title2|
  assert_equal [ title1, title2 ].sort, @suggested_titles.sort,
               "Expected both '#{title1}' and '#{title2}' to be suggested without repeat, got #{@suggested_titles.inspect}"
end

Then("I should see a Suggestion for either {string} or {string}") do |title1, title2|
  actual = find("[data-testid='suggested-tune-title']").text.strip
  assert_includes [ title1, title2 ], actual, "Expected Suggestion for '#{title1}' or '#{title2}', got '#{actual}'"
end

Then("I should be invited to add Tunes or import from thesession.org") do
  assert_equal suggestion_path, current_path
  assert page.has_link?("Add Tune"), "Expected an 'Add Tune' link inviting the Musician to add Tunes (UC03)"
  assert page.has_content?(/thesession\.org/i), "Expected an invitation to import from thesession.org (UC04)"
end
