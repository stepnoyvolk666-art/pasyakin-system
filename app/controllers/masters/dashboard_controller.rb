class Masters::DashboardController < ApplicationController
  before_action :authenticate_master!

  def index
    @master = current_master
    @objects = @master ? @master.registry_objects.order(created_at: :desc) : []
  end

  private

  def authenticate_master!
    redirect_to masters_login_path, alert: 'Please sign in' unless session[:master_id]
  end

  helper_method :current_master
  def current_master
    @current_master ||= Master.find_by(id: session[:master_id])
  end
end
