# frozen_string_literal: true

require "prawn"
require "prawn-svg"
require "rqrcode"

# Сервис для генерации PDF сертификатов с QR-кодом
class CertificateGenerator
  BASE_DOMAIN = ENV.fetch("BASE_DOMAIN", "https://pasyakin-system.stepnoy-volk.ru")

  def initialize(object)
    @object = object
  end

  # Генерация PDF сертификата
  def generate_pdf
    Prawn::Document.new(page_size: "A4", page_layout: :landscape) do |pdf|
      # Настройка шрифтов
      pdf.font "Helvetica"

      # Заголовок
      pdf.text "PASYAKIN SYSTEM", size: 32, style: :bold, align: :center
      pdf.move_down 10
      pdf.text "OFFICIAL CERTIFICATE", size: 18, style: :bold, align: :center
      pdf.move_down 30

      # Линия разделитель
      pdf.stroke_horizontal_rule
      pdf.move_down 20

      # Информация об объекте
      pdf.text "Registry Index:", size: 12, style: :bold
      pdf.text @object.registry_index.to_s, size: 16, style: :bold
      pdf.move_down 15

      pdf.text "Object Name:", size: 12, style: :bold
      pdf.text @object.name.to_s, size: 14
      pdf.move_down 15

      pdf.text "Master:", size: 12, style: :bold
      pdf.text @object.master.name.to_s, size: 14
      pdf.move_down 15

      pdf.text "Company:", size: 12, style: :bold
      pdf.text @object.master.company.to_s, size: 14
      pdf.move_down 15

      pdf.text "Origin:", size: 12, style: :bold
      pdf.text @object.origin.to_s, size: 14
      pdf.move_down 15

      pdf.text "Material:", size: 12, style: :bold
      pdf.text @object.material.to_s, size: 14
      pdf.move_down 15

      pdf.text "Year:", size: 12, style: :bold
      pdf.text @object.year.to_s, size: 14
      pdf.move_down 15

      pdf.text "Series:", size: 12, style: :bold
      pdf.text @object.series.to_s, size: 14
      pdf.move_down 30

      # Линия разделитель
      pdf.stroke_horizontal_rule
      pdf.move_down 20

      # Дата регистрации
      pdf.text "Registered:", size: 10
      pdf.text @object.created_at.strftime("%d %B %Y"), size: 12
      pdf.move_down 20

      # QR-код
      qr_url = "#{BASE_DOMAIN}/registry/#{@object.registry_index}"
      qr = RQRCode::QRCode.new(qr_url)

      # Генерация SVG QR-кода
      svg_content = generate_qr_svg(qr)
      pdf.svg svg_content, width: 120, height: 120, position: :right
      pdf.move_down 10

      # Подпись под QR-кодом
      pdf.text "Scan to verify:", size: 8, align: :right
      pdf.text qr_url, size: 8, align: :right

      # Нижний колонтитул
      pdf.move_down 30
      pdf.font_size 8
      pdf.text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center
      pdf.text "This certificate is generated electronically and is valid without signature.", align: :center, size: 7
    end
  end

  # Генерация QR-кода в формате SVG
  def generate_qr_svg(qr)
    svg = <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="120" height="120">
        <rect width="120" height="120" fill="white"/>
    SVG

    # Получаем матрицу QR-кода
    matrix = qr.modules

    # Размер каждого модуля (пикселя)
    module_size = 120.0 / matrix.size

    matrix.size.times do |y|
      matrix.size.times do |x|
        if matrix[y, x]
          svg += %(<rect x="#{x * module_size}" y="#{y * module_size}" width="#{module_size}" height="#{module_size}" fill="black"/>\n)
        end
      end
    end

    svg += "</svg>"
    svg
  end

  # Генерация только QR-кода (PNG)
  def generate_qr_code
    qr_url = "#{BASE_DOMAIN}/registry/#{@object.registry_index}"
    qr = RQRCode::QRCode.new(qr_url)

    qr.as_png(
      bit_depth: 1,
      border_modules: 4,
      color_mode: ChunkyPNG::COLOR_GRAYSCALE,
      color: "black",
      file: nil,
      fill: "white",
      module_px_size: 10,
      resize_exactly_to: false,
      resize_gte_to: false,
      size: 200
    )
  end

  # Сохранение PDF в файл
  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end
end
