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
      # Generate QR code
      qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
      qr = RQRCode::QRCode.new(qr_url)
      @qr_code_svg = qr.as_svg(module_size: 4, color: "000", fill: "ffffff").html_safe
      
      # Prepare data for template
      @object_name = @object.name
      @master_name = @object.master&.name || "Unknown Master"
      @origin = @object.origin || "Unknown"
      @material = @object.material || "Unknown"
      @year = @object.year.to_s
      @series = @object.series || "Unknown"
      @registry_index = @object.registry_index
      @verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
      
      # Render PDF from HTML template
      respond_to do |format|
        format.pdf do
          render pdf: "certificate-#{@object.registry_index}",
                 template: "trace/certificate.html.erb",
                 layout: false,
                 disposition: "inline",
                 page_size: "A4",
                 margin: { top: 10, bottom: 10, left: 10, right: 10 },
                 encoding: "UTF-8"
        end
      end
    else
      redirect_to trace_path, alert: "Объект не найден"
    end
  end

  private

  def BASE_DOMAIN
    ENV.fetch("BASE_DOMAIN", "https://pasyakin-system.stepnoy-volk.ru")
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
