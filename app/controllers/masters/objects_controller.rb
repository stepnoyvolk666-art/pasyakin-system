class Masters::ObjectsController < ApplicationController
  before_action :authenticate_master!
  before_action :set_object, only: [:edit, :update, :delete_photo]

  def new
    @object = RegistryObject.new
  end

  def create
    @object = current_master.registry_objects.build(object_params)
    @object.registry_index = generate_registry_index(@object)
    @object.moderation_status = 'pending_review'

    if @object.save
      redirect_to masters_dashboard_path, notice: 'Object submitted for moderation'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # Фильтруем пустые файлы из photo_files
    if params[:registry_object][:photo_files].present?
      params[:registry_object][:photo_files] = params[:registry_object][:photo_files].reject(&:blank?)
    end

    if @object.update(object_params)
      redirect_to masters_dashboard_path, notice: 'Object updated successfully'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def delete_photo
    blob = ActiveStorage::Blob.find(params[:id])
    attachment = @object.photo_files.find { |a| a.blob_id == blob.id }
    if attachment
      attachment.purge
      render json: { success: true }
    else
      render json: { success: false, error: 'Photo not found' }, status: :not_found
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
      :name, :origin, :material, :year, :series,
      photo_files: []
    )
  end

  def generate_registry_index(object)
    series = object.series.to_s.upcase
    country_code = object.origin.to_s.upcase.gsub(/[^A-Z]/, '').first(2) || 'XX'
    random_id = SecureRandom.alphanumeric(6).upcase
    
    index = "#{series}.#{country_code}.#{random_id}"
    
    # Ensure uniqueness
    while RegistryObject.exists?(registry_index: index)
      random_id = SecureRandom.alphanumeric(6).upcase
      index = "#{series}.#{country_code}.#{random_id}"
    end
    
    index
  end
end
