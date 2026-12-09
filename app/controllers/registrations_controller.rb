class RegistrationsController < ApplicationController
  def new
  end

  def create
    result = Web::Container.register_musician(session: session).call(
      username: params[:username],
      credentials: params[:password],
      credentials_confirmation: params[:password_confirmation]
    )

    if result.success?
      redirect_to tunebook_path
    else
      @username = params[:username]
      @error_message = result.error_message
      render :new, status: :unprocessable_entity
    end
  end
end
