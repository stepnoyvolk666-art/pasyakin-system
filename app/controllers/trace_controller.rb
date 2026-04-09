class TraceController < ApplicationController
  def show
  end

  def verify
    @index = params[:index]
    # Только одобренные объекты
    @object = RegistryObject.approved.find_by(registry_index: @index)
    @trace = @object&.trace

    respond_to do |format|
      format.html
      format.json { render json: trace_response }
    end
  end

  # Скачивание PDF сертификата
  def download_certificate
    @object = RegistryObject.includes(:master).find_by(registry_index: params[:index])

    if @object && @object.approved?
      # Генерируем PDF on-demand
      generator = CertificateGenerator.new(@object)
      pdf_data = generator.generate_pdf.render

      send_data pdf_data,
                filename: "certificate-#{@object.registry_index}.pdf",
                type: "application/pdf",
                disposition: "inline"
    else
      redirect_to trace_path, alert: "Объект не найден или не одобрен"
    end
  end

  private

  def trace_response
    if @object && @object.approved?
      {
        status: 'APPROVED',
        object: @object.name,
        master: @object.master.name,
        registry: @object.series,
        date: (@object.reviewed_at || @object.created_at).strftime('%d %B %Y'),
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
