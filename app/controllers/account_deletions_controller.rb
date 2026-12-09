class AccountDeletionsController < ApplicationController
  def new
    unless current_sign_in
      redirect_to root_path
    end
  end

  def create
    unless current_sign_in
      redirect_to root_path
      return
    end

    Web::Container.delete_account(session: session).call
    redirect_to root_path
  end
end
