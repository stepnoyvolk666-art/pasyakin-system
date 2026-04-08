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
      # Если сертификат есть и сохранён в minio — редиректим на него
      if @object.certificate_pdf.attached?
        # Перегенерируем если старый сертификат на local сервисе
        if @object.certificate_pdf.blob&.service_name == 'local'
          @object.regenerate_certificate!
        end
        redirect_to Rails.application.routes.url_helpers.rails_storage_proxy_url(@object.certificate_pdf, only_path: true), allow_other_host: true
      else
        # Fallback: генерируем на лету если ещё не сохранён
        generator = CertificateGenerator.new(@object)
        pdf_data = generator.generate_pdf.render

        send_data pdf_data,
                  filename: "certificate-#{@object.registry_index}.pdf",
                  type: "application/pdf",
                  disposition: "inline"
      end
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
