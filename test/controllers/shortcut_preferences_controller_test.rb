require "test_helper"

class ShortcutPreferencesControllerTest < ActionDispatch::IntegrationTest
  SHORTCUT_MARKUP = "[aria-keyshortcuts], [data-shortcut], [data-controller='practice-shortcuts']"

  test "disables and enables Shortcuts" do
    register
    get profile_path
    assert_select "button", text: "Disable Shortcuts"

    patch shortcut_preference_path, params: { enabled: "false" }
    assert_redirected_to profile_path
    assert_equal "Shortcuts disabled.", flash[:notice]
    assert_not musician.shortcuts_enabled?
    follow_redirect!
    assert_select "button", text: "Enable Shortcuts"

    patch shortcut_preference_path, params: { enabled: "true" }
    assert_redirected_to profile_path
    assert_equal "Shortcuts enabled.", flash[:notice]
    assert musician.shortcuts_enabled?
  end

  test "leaves the preference unchanged when the request makes no sense" do
    register

    [ { enabled: "maybe" }, { enabled: "" }, {} ].each do |params|
      patch shortcut_preference_path, params: params
      assert_redirected_to profile_path
      assert_nil flash[:notice]
      assert musician.shortcuts_enabled?
    end
  end

  test "sends a signed-out visitor to the landing page" do
    patch shortcut_preference_path, params: { enabled: "false" }
    assert_redirected_to root_path
  end

  test "changing credentials leaves the preference unchanged" do
    register
    patch shortcut_preference_path, params: { enabled: "false" }
    patch credentials_path, params: {
      current_password: "secret123", new_password: "secret456", new_password_confirmation: "secret456"
    }

    assert_not musician.shortcuts_enabled?
  end

  test "Suggestion has a Shortcut for every on-screen control when Shortcuts are enabled" do
    register
    add_tunes

    get suggestion_path
    assert_select "[data-controller='practice-shortcuts'][data-action='keydown@window->practice-shortcuts#handleKeydown']"
    %w[d s Space 1 2 3].each do |key|
      assert_select "[aria-keyshortcuts='#{key}'][data-shortcut='#{key}'][data-practice-shortcuts-target='action']", count: 1
    end
  end

  test "Suggestion has on-screen controls but no Shortcuts when Shortcuts are disabled" do
    register
    tune = add_tunes.first
    patch shortcut_preference_path, params: { enabled: "false" }

    get suggestion_path
    assert_controls dots_label: "Show Dots"
    assert_select SHORTCUT_MARKUP, count: 0

    get suggestion_path # so that both Tunes have been suggested, and can have their Dots disclosed
    { "preview" => "Show the Rest", "full" => "Hide Dots", "hidden" => "Show Dots" }.each do |scope, dots_label|
      get dots_path(tune_id: tune.id, scope: scope)
      assert_response :success
      assert_controls dots_label: dots_label
      assert_select SHORTCUT_MARKUP, count: 0
    end
  end

  private

  def register
    post registrations_path, params: { username: "presser", password: "secret123", password_confirmation: "secret123" }
  end

  def musician
    Web::Container.musician_repository.find_by_username("presser")
  end

  def add_tunes
    [ "The Kesh Jig", "Cooley's" ].map do |title|
      Web::Container.tunebook_repository.add_tune(
        musician.tunebook.id, Music::Tune.new(title: title, dots: "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|")
      )
    end
  end

  def assert_controls(dots_label:)
    assert_select "a.btn", text: dots_label
    assert_select "button", text: "Skip"
    assert_select "button", text: "Record Practice Complete"
    assert_select "button.conf", count: 3
  end
end
