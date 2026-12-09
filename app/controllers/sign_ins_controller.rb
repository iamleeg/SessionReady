class SignInsController < ApplicationController
  def new
  end

  def create
    result = Web::Container.log_in_musician(session: session).call(
      username: params[:username],
      credentials: params[:password]
    )

    if result.success?
      if result.next_action == :show_suggestion
        redirect_to suggestion_path
      else
        redirect_to tunebook_path
      end
    else
      @username = params[:username]
      @error_message = result.error_message
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    if current_sign_in
      Web::Container.log_out_musician(session: session).call
    end

    redirect_to root_path
  end
end
