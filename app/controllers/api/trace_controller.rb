module Api
  class TraceController < ApplicationController
    def show
      index = params[:index]
      object = RegistryObject.find_by(registry_index: index)

      respond_to do |format|
        if object
          format.json do
            render json: {
              status: "APPROVED",
              object: object.name,
              master: object.master.name,
              registry: object.series,
              date: object.created_at.strftime("%d %B %Y"),
              certificate_pdf_url: trace_verify_url(index, format: :pdf)
            }
          end
          format.pdf do
            trace = object.trace || object.create_trace(status: 'APPROVED')
            pdf = CertificateGenerator.new(object, trace).generate_pdf.render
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
            redirect_to trace_path, alert: "Object not found"
          end
        end
      end
    end
  end
end
