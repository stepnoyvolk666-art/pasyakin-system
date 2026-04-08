class RegistryController < ApplicationController
  def index
    @objects = RegistryObject.includes(:master).approved.order(created_at: :desc).page(params[:page]).per(12)
  end

  def show
    @object = RegistryObject.find_by!(registry_index: params[:slug])
    # Показываем только approved объекты
    redirect_to registry_index_path, alert: 'Object not found or pending moderation' unless @object.approved?
  rescue ActiveRecord::RecordNotFound
    redirect_to registry_index_path, alert: 'Object not found'
  end
end
