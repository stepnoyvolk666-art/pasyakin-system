class RegistryController < ApplicationController
  def index
    @objects = RegistryObject.includes(:master).all
  end

  def show
    @object = RegistryObject.find_by!(registry_index: params[:slug])
  rescue ActiveRecord::RecordNotFound
    redirect_to registry_index_path, alert: 'Object not found'
  end
end
