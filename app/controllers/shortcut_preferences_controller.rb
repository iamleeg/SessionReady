class ShortcutPreferencesController < ApplicationController
  BOOLEANS = { "true" => true, "false" => false }.freeze

  def update
    unless current_sign_in
      redirect_to root_path
      return
    end

    result = Web::Container.change_shortcut_preference(session: session).call(
      enabled: BOOLEANS[params[:enabled].to_s]
    )

    redirect_to profile_path, notice: "Shortcuts #{result.musician.shortcuts_enabled? ? "enabled" : "disabled"}."
  rescue Authentication::ContractError
    redirect_to profile_path
  end
end
