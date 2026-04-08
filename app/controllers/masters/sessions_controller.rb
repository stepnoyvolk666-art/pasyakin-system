class Masters::SessionsController < ApplicationController
  def new
  end

  def create
    master = Master.find_by(email: params[:master][:email])

    if master&.valid_password?(params[:master][:password])
      session[:master_id] = master.id
      # Admins go to admin dashboard, masters go to master dashboard
      if master.admin?
        redirect_to admin_dashboard_path, notice: 'Welcome back, Administrator!'
      else
        redirect_to masters_dashboard_path, notice: 'Welcome back!'
      end
    else
      flash.now[:alert] = 'Invalid email or password'
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:master_id] = nil
    redirect_to root_path, notice: 'Signed out successfully'
  end
end
