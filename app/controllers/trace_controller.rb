class TraceController < ApplicationController
  def show
  end

  def verify
    @index = params[:index]
    @object = RegistryObject.find_by(registry_index: @index)
    @trace = @object&.trace

    respond_to do |format|
      format.html
      format.json { render json: trace_response }
    end
  end

  # Скачивание PDF сертификата
  def download_certificate
    @object = RegistryObject.find_by(registry_index: params[:index])
    @trace = @object&.trace

    if @object && @trace
      generator = CertificateGenerator.new(@object, @trace)
      pdf_data = generator.generate_pdf.render

      # Открывать в браузере (inline) вместо скачивания
      send_data pdf_data,
                filename: "certificate-#{@object.registry_index}.pdf",
                type: "application/pdf",
                disposition: "inline"
    else
      redirect_to trace_path, alert: "Объект не найден"
    end
  end

  private

  def trace_response
    if @object
      {
        status: 'APPROVED',
        object: @object.name,
        master: @object.master.name,
        registry: @object.series,
        date: @object.created_at.strftime('%d %B %Y'),
        unique_code: @object.formatted_unique_code,
        certificate_url: download_certificate_trace_path(@object.registry_index)
      }
    else
      {
        status: 'NOT_FOUND',
        message: 'Запись не найдена. Предоставленный индекс не зарегистрирован.'
      }
    end
  end
end
