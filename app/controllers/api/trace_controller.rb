module Api
  class TraceController < ApplicationController
    def show
      index = params[:index]
      # Только одобренные объекты
      object = RegistryObject.approved.find_by(registry_index: index)

      respond_to do |format|
        if object
          format.json do
            render json: {
              status: "APPROVED",
              object: object.name,
              master: object.master.name,
              registry: object.series,
              date: (object.reviewed_at || object.created_at).strftime("%d %B %Y"),
              registry_index: object.registry_index,
              certificate_url: download_certificate_trace_path(object.registry_index),
              object_url: registry_path(object.registry_index)
            }
          end
          format.pdf do
            generator = CertificateGenerator.new(object)
            pdf = generator.generate_pdf.render
            send_data pdf,
                      filename: "certificate-#{object.registry_index}.pdf",
                      type: "application/pdf",
                      disposition: :inline
          end
        else
          format.json do
            render json: {
              status: "NOT_FOUND",
              message: "Запись не найдена. Предоставленный индекс не зарегистрирован."
            }, status: :not_found
          end
          format.pdf do
            redirect_to trace_path, alert: "Object not found or not approved"
          end
        end
      end
    end
  end
end
