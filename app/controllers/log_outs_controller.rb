class LogOutsController < ApplicationController
  def destroy
    if current_context
      Web::Container.log_out_musician(session: session).call
    end

    redirect_to root_path
  end
end
