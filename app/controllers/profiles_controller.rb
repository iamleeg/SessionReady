class ProfilesController < ApplicationController
  def show
    unless current_sign_in
      redirect_to root_path
      return
    end

    @musician = current_musician
  end

  def update
    unless current_sign_in
      redirect_to root_path
      return
    end

    Web::Container.update_profile_preferences(session: session).call(
      dots_display_mode: params[:dots_display_mode].to_s
    )

    redirect_to profile_path, notice: "Profile preferences updated."
  rescue Authentication::ContractError
    redirect_to profile_path
  end
end
