class CredentialsController < ApplicationController
  def edit
    unless current_context
      redirect_to root_path
    end
  end

  def update
    unless current_context
      redirect_to root_path
      return
    end

    result = Web::Container.update_credentials(session: session).call(
      current_credentials: params[:current_password],
      new_credentials: params[:new_password],
      new_credentials_confirmation: params[:new_password_confirmation]
    )

    if result.success?
      redirect_to tunebook_path, notice: "Credentials updated."
    else
      @error_message = result.error_message
      render :edit, status: :unprocessable_entity
    end
  end
end
