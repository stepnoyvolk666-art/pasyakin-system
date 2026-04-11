# frozen_string_literal: true

class CertificateGenerator
  require 'prawn'
  require 'prawn-svg'
  require 'rqrcode'

  LOGO_SVG = File.read(Rails.root.join('public', 'logo.svg'))
  FONT_DIR = Rails.root.join('app', 'assets', 'fonts').to_s

  def initialize(registry_object)
    @object = registry_object
  end

  def generate_pdf
    obj = @object
    base_url = Rails.application.routes.default_url_options[:host] || ENV.fetch('APP_BASE_URL', 'https://pasyakin-system.stepnoy-volk.ru')

    Prawn::Document.new(page_size: 'A4', margin: 0) do
      # Register Cyrillic-supporting font
      font_families.update(
        'DejaVu' => {
          normal: "#{FONT_DIR}/DejaVuSans.ttf",
          bold: "#{FONT_DIR}/DejaVuSans-Bold.ttf"
        }
      )
      font 'DejaVu'

      # Full page background
      fill_color 'f5f5f3'
      fill_rectangle [0, cursor], bounds.width, bounds.height

      # Content area - centered, compact
      content_width = 500
      content_x = (bounds.width - content_width) / 2
      content_y = cursor - 20

      bounding_box([content_x, content_y], width: content_width, height: bounds.height - 40) do
        # Header: Logo + Text centered together on same baseline
        move_down 15

        # Calculate centering offset for logo + text block
        logo_width = 45
        text_block_width = 220
        total_width = logo_width + 15 + text_block_width
        header_start_x = (content_width - total_width) / 2

        # Logo and text in same bounding box for alignment
        bounding_box([header_start_x, cursor], width: total_width, height: 40) do
          # Logo
          begin
            svg LOGO_SVG, width: logo_width, at: [0, 0]
          rescue
            text "LOGO", size: 10, color: '919190'
          end

          # Text next to logo, same vertical level
          bounding_box([logo_width + 10, 5], width: text_block_width, height: 35) do
            text "PASYAKIN SYSTEM", size: 15, style: :bold, color: '6b6b6b', letter_spacing: 2
            move_down 1
            text "House of Masters", size: 11, color: '999999', letter_spacing: 1
          end
        end

        move_down 40
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # Title
        move_down 10
        text "REGISTRY CERTIFICATE", align: :center, size: 18, style: :bold, color: '555555', letter_spacing: 3
        move_down 2
        text "OF AUTHENTICITY", align: :center, size: 13, color: '555555', letter_spacing: 2

        move_down 8
        stroke_horizontal_rule

        # Description
        move_down 8
        text "This document certifies that the object listed below is officially", align: :center, size: 10, color: '999999'
        move_down 1
        text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 10, color: '999999'

        move_down 8
        stroke_horizontal_rule

        # Info rows - single line: "Label: Value"
        move_down 8
        info_data = [
          ["Registry Number", obj.registry_index],
          ["Object", obj.name],
          ["Master", "#{obj.master&.name || 'Unknown'} / #{obj.master&.company || ''}"],
          ["Country of Origin", obj.origin],
          ["Material", obj.material],
          ["Year", obj.year.to_s],
          ["Series", obj.series],
          ["Registry Status", "APPROVED"],
          ["Date of Registration", (obj.reviewed_at || obj.created_at).strftime("%d %B %Y")]
        ]

        info_data.each do |label, value|
          # Label in gray, value in bold black — same line
          label_text = "#{label}: "
          label_width = width_of(label_text, size: 9)

          text_box label_text, at: [0, cursor], size: 9, color: '666666', width: label_width + 5, height: 14
          text_box value.to_s, at: [label_width + 5, cursor], size: 11, style: :bold, color: '333333', width: content_width - label_width - 5, height: 14

          move_down 16
          stroke_color 'dddddd'
          stroke_horizontal_rule
          move_down 2
          stroke_color 'cccccc'
        end

        # Verification section
        move_down 8
        text "Online Verification", align: :center, size: 9, color: '666666', letter_spacing: 1
        move_down 2
        text "#{base_url}/trace/#{obj.registry_index}", align: :center, size: 9, color: '999999'

        # Barcode - centered
        move_down 6
        barcode_width = 200
        barcode_start_x = (content_width - barcode_width) / 2
        50.times do |i|
          x = barcode_start_x + i * 4
          stroke_color '999999'
          stroke_vertical_line cursor, cursor - 5, at: x
        end
        move_down 10

        # Signature
        move_down 15
        text "_________________________", align: :center, size: 10, color: 'cccccc'
        move_down 4
        text "PASYAKIN SYSTEM", align: :center, size: 11, color: '666666'
        move_down 2
        text "Strategic Advisor · Compliance & Risk", align: :center, size: 9, color: '999999'

        # Footer line
        move_down 12
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # QR Code - centered
        move_down 8
        qr_url = "#{base_url}/registry/#{obj.registry_index}"
        qr = RQRCode::QRCode.new(qr_url)
        qr_svg = qr.as_svg(module_size: 3, shape_rendering: 'crispEdges', color: '000', fill: 'fff')
        begin
          svg qr_svg, width: 70, at: [content_width / 2 - 35, cursor - 35]
        rescue
          text "QR: #{qr_url}", align: :center, size: 7, color: '999999'
        end

        # Footer text
        move_down 8
        text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 7, color: 'bbbbbb', letter_spacing: 0.5
      end
    end
  end
end
