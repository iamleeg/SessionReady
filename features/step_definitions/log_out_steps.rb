Given("I am signed in as {string} with password {string}") do |username, password|
  visit root_path
  click_link "Create Account"
  fill_in "Username", with: username
  fill_in "Password", with: password
  fill_in "Confirm Password", with: password
  click_button "Create Account"
  assert page.has_content?(username), "Expected to be signed in as '#{username}'"
end

When("I ask to sign out") do
  click_link "Profile"
  click_button "Log Out"
end

Then("I should be on the default view offering registration or login") do
  assert_equal root_path, current_path
  assert page.has_link?("Create Account"), "Expected landing page to offer registration (UC01)"
  assert page.has_link?("Log In"), "Expected landing page to offer login (UC02)"
end

Then("my Tunebook should no longer be accessible") do
  visit tunebook_path
  assert_equal root_path, current_path
  assert page.has_link?("Log In"), "Expected redirect to landing page when signed out"
end
