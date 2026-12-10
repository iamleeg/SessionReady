When("I ask to delete my account") do
  click_link "Profile"
  click_link "Delete Account"
end

Then("I should be warned that my Tunebook will be lost") do
  assert page.has_content?(/tunebook.*lost/i), "Expected warning that the Tunebook will be lost"
end

When("I confirm account deletion") do
  click_button "Confirm Delete Account"
end

When("I cancel account deletion") do
  click_link "Cancel"
end
