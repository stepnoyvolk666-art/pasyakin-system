# frozen_string_literal: true

class CertificateGenerator
  require 'prawn'
  require 'prawn-svg'
  require 'rqrcode'

  LOGO_SVG = File.read(Rails.root.join('public', 'logo.svg'))

  def initialize(registry_object)
    @object = registry_object
  end

  def generate_pdf
    obj = @object

    Prawn::Document.new(page_size: 'A4', margin: 0) do
      # Full page background
      fill_color 'f5f5f3'
      fill_rectangle [0, cursor], bounds.width, bounds.height

      # Content area
      content_width = 500
      content_x = (bounds.width - content_width) / 2
      content_y = cursor - 30

      bounding_box([content_x, content_y], width: content_width, height: bounds.height - 60) do
        # Header with logo
        move_down 15
        begin
          svg LOGO_SVG, width: 80, at: [content_width / 2 - 40, cursor - 40]
        rescue
          # Fallback
          text "PASYAKIN SYSTEM", align: :center, size: 18, style: :bold, color: '6b6b6b'
        end
        move_down 30
        text "House of Masters", align: :center, size: 14, color: '999999', letter_spacing: 1

        move_down 12
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # Title
        move_down 12
        text "REGISTRY CERTIFICATE", align: :center, size: 20, style: :bold, color: '555555', letter_spacing: 3
        move_down 3
        text "OF AUTHENTICITY", align: :center, size: 14, color: '555555', letter_spacing: 2

        move_down 10
        stroke_horizontal_rule

        # Description
        move_down 10
        text "This document certifies that the object listed below is officially", align: :center, size: 11, color: '999999'
        move_down 2
        text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 11, color: '999999'

        move_down 10
        stroke_horizontal_rule

        # Info rows
        move_down 10
        info_data = [
          ["Registry Number", obj.registry_index],
          ["Object", obj.name],
          ["Master", "#{obj.master&.name || 'Unknown'}\n#{obj.master&.company || ''}"],
          ["Country of Origin", obj.origin],
          ["Material", obj.material],
          ["Year", obj.year.to_s],
          ["Series", obj.series],
          ["Registry Status", "APPROVED"],
          ["Date of Registration", (obj.reviewed_at || obj.created_at).strftime("%d %B %Y")]
        ]

        info_data.each do |label, value|
          text "#{label}:", size: 10, style: :normal, color: '666666', letter_spacing: 1
          move_down 2
          text value.to_s, size: 13, style: :bold, color: '333333'
          move_down 4
          stroke_color 'dddddd'
          stroke_horizontal_rule
          move_down 2
          stroke_color 'cccccc'
        end

        # Verification section
        move_down 10
        text "Online Verification", align: :center, size: 10, color: '666666', letter_spacing: 1
        move_down 3
        text "pasyakinsystem.com/trace/#{obj.registry_index}", align: :center, size: 10, color: '999999'

        # Barcode
        move_down 8
        50.times do |i|
          x = i * 4
          stroke_color '999999'
          stroke_vertical_line cursor, cursor - 6, at: x
        end

        # Signature
        move_down 20
        text "_________________________", align: :center, size: 11, color: 'cccccc'
        move_down 6
        text "PASYAKIN SYSTEM", align: :center, size: 12, color: '666666'
        move_down 3
        text "Strategic Advisor · Compliance & Risk", align: :center, size: 10, color: '999999'

        # Footer line
        move_down 15
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # QR Code
        move_down 10
        qr_url = "https://pasyakin-system.stepnoy-volk.ru/registry/#{obj.registry_index}"
        qr = RQRCode::QRCode.new(qr_url)
        qr_svg = qr.as_svg(module_size: 4, shape_rendering: 'crispEdges', color: '000', fill: 'fff')
        begin
          svg qr_svg, width: 80, at: [content_width / 2 - 40, cursor - 40]
        rescue
          # Fallback if QR SVG fails
          text "QR: #{qr_url}", align: :center, size: 8, color: '999999'
        end

        # Footer text
        move_down 10
        text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 8, color: 'bbbbbb', letter_spacing: 0.5
      end
    end
  end
end
