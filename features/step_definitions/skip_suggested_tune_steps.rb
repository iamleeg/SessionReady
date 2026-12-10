Given("my Tunebook contains a Tune titled {string} practised on {string} with Confidence {int}") do |title, last_practised, confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  Web::Container.tunebook_repository.add_tune(
    musician.tunebook.id,
    Music::Tune.new(title: title, last_practised: last_practised, confidence: confidence)
  )
end

When("I skip the suggested Tune") do
  @last_practised_title = find("[data-testid='suggested-tune-title']").text.strip
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == @last_practised_title }
  @previous_last_practised = tune&.last_practised
  @previous_confidence = tune&.confidence
  click_button "Skip"
end

Then("the skipped Tune should have its Last Practised and Confidence unchanged") do
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == @last_practised_title }
  assert_not_nil tune, "Expected Tune '#{@last_practised_title}' in Tunebook"
  if @previous_last_practised.nil?
    assert_nil tune.last_practised, "Expected Last Practised to remain nil for skipped Tune"
  else
    assert_equal @previous_last_practised, tune.last_practised,
                 "Expected Last Practised to remain '#{@previous_last_practised}' for skipped Tune"
  end
  if @previous_confidence.nil?
    assert_nil tune.confidence, "Expected Confidence to remain nil for skipped Tune"
  else
    assert_equal @previous_confidence, tune.confidence,
                 "Expected Confidence to remain #{@previous_confidence} for skipped Tune"
  end
end
