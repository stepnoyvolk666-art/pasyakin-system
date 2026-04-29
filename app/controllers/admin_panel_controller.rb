class AdminPanelController < ApplicationController
  layout 'admin'
  before_action :authenticate_admin!

  def index
    @masters = Master.order(created_at: :desc)
    @pending_objects = RegistryObject.pending_review.includes(:master).order(created_at: :desc)
    @recent_objects = RegistryObject.includes(:master).order(created_at: :desc).limit(10)
    @stats = {
      total_masters: Master.count,
      total_objects: RegistryObject.count,
      approved_objects: RegistryObject.approved.count,
      pending_objects: RegistryObject.pending_review.count,
      rejected_objects: RegistryObject.rejected.count
    }
  end

  # Управление мастерами
  def create_master
    master = Master.new(
      name: params[:master][:name],
      email: params[:master][:email],
      company: params[:master][:company],
      password: params[:master][:password],
      password_confirmation: params[:master][:password_confirmation],
      role: 'master'
    )

    if master.save
      redirect_to admin_dashboard_path, notice: "Master #{master.name} created successfully"
    else
      redirect_to admin_dashboard_path, alert: "Error creating master: #{master.errors.full_messages.join(', ')}"
    end
  end

  def delete_master
    master = Master.find(params[:id])
    if master.destroy
      redirect_to admin_dashboard_path, notice: "Master #{master.name} deleted"
    else
      redirect_to admin_dashboard_path, alert: "Error deleting master"
    end
  end

  # Управление админами
  def create_admin
    admin = Master.new(
      name: params[:admin][:name],
      email: params[:admin][:email],
      company: params[:admin][:company] || 'PASYAKIN SYSTEM',
      password: params[:admin][:password],
      password_confirmation: params[:admin][:password_confirmation],
      role: 'admin'
    )

    if admin.save
      redirect_to admin_dashboard_path, notice: "Admin #{admin.name} created successfully"
    else
      redirect_to admin_dashboard_path, alert: "Error creating admin: #{admin.errors.full_messages.join(', ')}"
    end
  end

  def delete_admin
    admin = Master.find(params[:id])

    # Проверка: нельзя удалить последнего админа
    admin_count = Master.admin.count
    if admin_count <= 1
      redirect_to admin_dashboard_path, alert: "Cannot delete the last admin. At least one admin must exist."
      return
    end

    # Нельзя удалить самого себя
    if admin.id == current_admin_master.id
      redirect_to admin_dashboard_path, alert: "Cannot delete your own admin account."
      return
    end

    if admin.destroy
      redirect_to admin_dashboard_path, notice: "Admin #{admin.name} deleted"
    else
      redirect_to admin_dashboard_path, alert: "Error deleting admin"
    end
  end

  # Модерация объектов
  def approve_object
    object = RegistryObject.find(params[:id])
    object.approve!(current_admin_master)
    redirect_to admin_dashboard_path, notice: "Object #{object.name} approved and published"
  end

  def reject_object
    object = RegistryObject.find(params[:id])
    comment = params[:admin_comment] || "Object rejected by administrator"
    object.reject!(current_admin_master, comment)
    redirect_to admin_dashboard_path, notice: "Object #{object.name} rejected"
  end

  def reset_object
    object = RegistryObject.find(params[:id])
    object.pending_review!
    redirect_to admin_dashboard_path, notice: "Object #{object.name} reset to pending review"
  end

  def delete_object
    object = RegistryObject.find(params[:id])
    object.destroy
    redirect_to admin_dashboard_path, notice: "Object #{object.name} deleted"
  end

  private

  def authenticate_admin!
    return redirect_to masters_login_path, alert: 'Access denied' unless session[:master_id]
    master = Master.find_by(id: session[:master_id])
    redirect_to masters_login_path, alert: 'Access denied' unless master&.admin?
  end

  helper_method :current_admin_master
  def current_admin_master
    @current_admin_master ||= Master.find_by(id: session[:master_id])
  end
end
