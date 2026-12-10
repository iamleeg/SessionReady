Given("my Tunebook contains a Tune titled {string} practiced on {string} with Confidence {int}") do |title, last_practiced, confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  Web::Container.tunebook_repository.add_tune(
    musician.tunebook.id,
    Music::Tune.new(title: title, last_practiced: last_practiced, confidence: confidence)
  )
end

When("I skip the suggested Tune") do
  @last_practiced_title = find("[data-testid='suggested-tune-title']").text.strip
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == @last_practiced_title }
  @previous_last_practiced = tune&.last_practiced
  @previous_confidence = tune&.confidence
  click_button "Skip"
end

Then("the skipped Tune should have its Last Practiced and Confidence unchanged") do
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = musician.tunebook.tunes.find { |t| t.title == @last_practiced_title }
  assert_not_nil tune, "Expected Tune '#{@last_practiced_title}' in Tunebook"
  if @previous_last_practiced.nil?
    assert_nil tune.last_practiced, "Expected Last Practiced to remain nil for skipped Tune"
  else
    assert_equal @previous_last_practiced, tune.last_practiced,
                 "Expected Last Practiced to remain '#{@previous_last_practiced}' for skipped Tune"
  end
  if @previous_confidence.nil?
    assert_nil tune.confidence, "Expected Confidence to remain nil for skipped Tune"
  else
    assert_equal @previous_confidence, tune.confidence,
                 "Expected Confidence to remain #{@previous_confidence} for skipped Tune"
  end
end
