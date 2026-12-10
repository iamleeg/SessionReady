# Scenarios tagged @javascript run in headless Chrome, in a window wide enough for the desktop layout.
Capybara.register_driver :headless_desktop_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")
  options.add_argument("--window-size=1280,900")
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end
Capybara.javascript_driver = :headless_desktop_chrome
