When("I ask to edit {string}") do |title|
  row = find("[data-testid='tunebook-tune']", text: title)
  within(row) do
    click_link "Edit"
  end
end

When("I update the Tune details with Title {string}, Tonic {string}, Mode {string}, Type {string}, Length {string}") do |title, tonic, mode, tune_type, length|
  fill_in "Title", with: title
  select tonic, from: "Key Tonic"
  select mode, from: "Key Mode"
  select tune_type, from: "Type"
  select length, from: "Length"
  click_button "Update Tune"
end

When("I update the Tune Title to {string}") do |title|
  fill_in "Title", with: title
  click_button "Update Tune"
end

When("I update the Tune with ABC Notation:") do |abc_text|
  fill_in "ABC Notation", with: abc_text
  click_button "Update Tune"
end

When("I clear the ABC Notation and save") do
  fill_in "ABC Notation", with: ""
  click_button "Update Tune"
end

When("I cancel editing the Tune") do
  click_link "Cancel"
end

Then("{string} should have key {string} {string}, type {string}, time signature {int}\\/{int}, length {int}, Last Practised {string}, and Confidence {int}") do |title, tonic, mode, tune_type, beats, unit, length, last_practised, confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == title }
  assert_not_nil tune, "Expected Tune '#{title}' in Tunebook"
  assert_equal tonic, tune.key_tonic
  assert_equal mode, tune.key_mode
  assert_equal tune_type, tune.tune_type
  assert_equal beats, tune.beats_per_bar
  assert_equal unit, tune.beat_unit
  assert_equal length, tune.length
  assert_equal last_practised, tune.last_practised
  assert_equal confidence, tune.confidence
end

Then("{string} should have no Dots") do |title|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == title }
  assert_not_nil tune, "Expected Tune '#{title}' in Tunebook"
  assert_nil tune.dots
end
