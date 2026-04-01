module Api
  class TraceController < ApplicationController
    def show
      index = params[:index]
      object = RegistryObject.find_by(registry_index: index)

      if object
        render json: {
          status: "APPROVED",
          object: object.name,
          master: object.master.name,
          registry: object.series,
          date: object.created_at.strftime("%d %B %Y")
        }
      else
        render json: {
          status: "NOT_FOUND",
          message: "Запись не найдена. Предоставленный индекс не зарегистрирован."
        }, status: :not_found
      end
    end
  end
end
