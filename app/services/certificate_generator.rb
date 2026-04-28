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
    base_url = ENV.fetch('APP_BASE_URL', 'https://pasyakin-system.stepnoy-volk.ru')

    Prawn::Document.new(page_size: 'A4', margin: 0) do
      font_families.update(
        'DejaVu' => {
          normal: "#{FONT_DIR}/DejaVuSans.ttf",
          bold: "#{FONT_DIR}/DejaVuSans-Bold.ttf"
        }
      )
      font 'DejaVu'

      fill_color 'f5f5f3'
      fill_rectangle [0, cursor], bounds.width, bounds.height

      content_width = 500
      content_x = (bounds.width - content_width) / 2

      bounding_box([content_x, cursor], width: content_width, height: cursor - 40) do
        # === HEADER: Logo + Text on same line, centered ===
        move_down 20

        logo_w = 40
        gap = 12
        header_h = 40
        text_area_w = content_width - logo_w - gap

        # Single bounding box for the entire header row
        # Inside this box: (0,0) = bottom-left, (0, header_h) = top-left
        bounding_box([0, header_h], width: content_width, height: header_h) do
          # Logo at top-left: svg at: [x, y] sets BOTTOM-LEFT corner
          # To place top of SVG at top of box, set y = 0 (bottom of box)
          begin
            svg LOGO_SVG, width: logo_w, at: [0, 0]
          rescue
            # ignore
          end

          # Text beside logo in its own box, same top alignment
          bounding_box([logo_w + gap, header_h], width: text_area_w, height: header_h) do
            text "PASYAKIN SYSTEM", size: 14, style: :bold, color: '6b6b6b'
            text "House of Masters", size: 10, color: '999999'
          end
        end

        move_down 35
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # === TITLE ===
        move_down 10
        text "REGISTRY CERTIFICATE", align: :center, size: 16, style: :bold, color: '555555', letter_spacing: 2
        move_down 2
        text "OF AUTHENTICITY", align: :center, size: 12, color: '555555', letter_spacing: 1

        move_down 8
        stroke_horizontal_rule

        # === DESCRIPTION ===
        move_down 8
        text "This document certifies that the object listed below is officially", align: :center, size: 9, color: '999999'
        move_down 1
        text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 9, color: '999999'

        move_down 8
        stroke_horizontal_rule

        # === INFO FIELDS ===
        move_down 8

        master_name = obj.master&.name || 'Unknown'
        master_workshop = obj.master&.workshop_name.presence || obj.master&.location.presence || ''
        master_display = master_workshop.empty? ? master_name : "#{master_name} / #{master_workshop}"
        reg_date = obj.reviewed_at || obj.created_at
        date_str = reg_date ? reg_date.strftime("%d %B %Y") : 'N/A'

        fields = [
          ["Registry Number", obj.registry_index.to_s],
          ["Object", obj.name.to_s],
          ["Master", master_display],
          ["Country of Origin", obj.origin.to_s],
          ["Material", obj.material.to_s],
          ["Year", obj.year.to_s],
          ["Series", obj.series.to_s],
          ["Registry Status", "APPROVED"],
          ["Date of Registration", date_str]
        ]

        fields.each do |label, value|
          full_line = "#{label}: #{value}"
          text full_line, size: 10, color: '333333'
          move_down 3
          stroke_color 'dddddd'
          stroke_horizontal_rule
          move_down 3
          stroke_color 'cccccc'
        end

        # === VERIFICATION ===
        move_down 8
        text "Online Verification", align: :center, size: 8, color: '666666', letter_spacing: 1
        move_down 2
        text "#{base_url}/trace/#{obj.registry_index}", align: :center, size: 8, color: '999999'

        # === BARCODE ===
        move_down 6
        bw = 200
        bx = (content_width - bw) / 2
        50.times do |i|
          x = bx + i * 4
          stroke_color '999999'
          stroke_vertical_line cursor, cursor - 5, at: x
        end
        move_down 10

        # === SIGNATURE ===
        move_down 12
        text "_________________________", align: :center, size: 10, color: 'cccccc'
        move_down 3
        text "PASYAKIN SYSTEM", align: :center, size: 10, color: '666666'
        move_down 2
        text "Strategic Advisor · Compliance & Risk", align: :center, size: 8, color: '999999'

        # === FOOTER LINE ===
        move_down 10
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # === QR CODE ===
        move_down 8
        qr_url = "#{base_url}/registry/#{obj.registry_index}"
        qr = RQRCode::QRCode.new(qr_url)
        qr_svg = qr.as_svg(module_size: 3, shape_rendering: 'crispEdges', color: '000', fill: 'fff')
        begin
          svg qr_svg, width: 60, at: [content_width / 2 - 30, cursor - 30]
        rescue
          # ignore
        end

        # === COPYRIGHT ===
        move_down 10
        text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 7, color: 'bbbbbb'
      end
    end
  end
end
