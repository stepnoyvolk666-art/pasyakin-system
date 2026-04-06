class Masters::ObjectsController < ApplicationController
  before_action :authenticate_master!
  before_action :set_object, only: [:edit, :update]

  def new
    @object = RegistryObject.new
  end

  def create
    @object = current_master.registry_objects.build(object_params)
    
    if @object.save
      # Создаем TRACE запись автоматически
      @object.create_trace(status: 'APPROVED')
      redirect_to masters_dashboard_path, notice: 'Object registered successfully'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @object.update(object_params)
      redirect_to masters_dashboard_path, notice: 'Object updated successfully'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def authenticate_master!
    redirect_to masters_login_path, alert: 'Please sign in' unless session[:master_id]
  end

  def current_master
    @current_master ||= Master.find_by(id: session[:master_id])
  end

  def set_object
    @object = current_master.registry_objects.find_by(registry_index: params[:id])
    redirect_to masters_dashboard_path, alert: 'Object not found' unless @object
  end

  def object_params
    params.require(:registry_object).permit(
      :name, :origin, :material, :year, :series, :registry_index, :photo, :photo_file, :master_id
    )
  end
end
