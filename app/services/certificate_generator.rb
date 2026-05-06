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

    Prawn::Document.new(page_size: 'A4', margin: 30) do
      font_families.update(
        'DejaVu' => {
          normal: "#{FONT_DIR}/DejaVuSans.ttf",
          bold: "#{FONT_DIR}/DejaVuSans-Bold.ttf"
        }
      )
      font 'DejaVu'

      content_width = 540
      content_x = (bounds.width - content_width) / 2

      bounding_box([content_x, cursor], width: content_width) do
        # Header - Logo and Text
        move_down 10

        logo_w = 35
        gap = 10
        header_h = 30
        text_area_w = content_width - logo_w - gap

        bounding_box([0, header_h], width: content_width, height: header_h) do
          begin
            svg LOGO_SVG, width: logo_w, at: [0, 0]
          rescue
            # ignore
          end

          bounding_box([logo_w + gap, header_h], width: text_area_w, height: header_h) do
            text "PASYAKIN SYSTEM", size: 12, style: :bold, color: '000000'
            text "House of Masters", size: 9, color: '666666'
          end
        end

        move_down 25
        stroke_color '000000'
        stroke_horizontal_rule

        # Title
        move_down 8
        text "REGISTRY CERTIFICATE", align: :center, size: 16, style: :bold, color: '000000'
        text "OF AUTHENTICITY", align: :center, size: 12, color: '000000'

        move_down 10
        stroke_horizontal_rule

        move_down 8
        text "This document certifies that the object listed below is officially", align: :center, size: 9, color: '666666'
        text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 9, color: '666666'

        move_down 10
        stroke_horizontal_rule

        # Info fields
        move_down 8

        master_name = obj.master&.name || 'Unknown'
        master_workshop = obj.master&.workshop_name.presence || obj.master&.location.presence || ''
        master_display = master_workshop.empty? ? master_name : "#{master_name} / #{master_workshop}"
        reg_date = obj.reviewed_at || obj.created_at
        date_str = reg_date ? reg_date.strftime("%d %B %Y") : 'N/A'
        city = obj.city.presence || obj.origin.to_s

        fields = [
          ["Registry number", obj.registry_index.to_s],
          ["Object", obj.name.to_s],
          ["Master", master_display],
          ["Country of origin", obj.origin.to_s],
          ["CITY", city],
          ["Registry status", "APPROVED"],
          ["Date of", ""],
          ["registration", date_str]
        ]

        fields.each do |label, value|
          text label, size: 10, color: '666666'
          move_down 2
          text value, size: 10, color: '000000'
          move_down 6
          stroke_color '000000'
          stroke_horizontal_rule
          move_down 6
        end

        # Verification
        move_down 8
        text "Online Verification", align: :center, size: 9, color: '666666'
        text "pasyakinsystem.com/trace/#{obj.registry_index}", align: :center, size: 9, color: '000000'

        move_down 15

        # Signature section
        text "PASYAKIN /", align: :center, size: 10, color: '000000', style: :bold
        text "PROBATUM", align: :center, size: 10, color: '000000', style: :bold

        move_down 20

        text "_________________________", align: :center, size: 10, color: '000000'
        move_down 3
        text "Sergey Pasyakin", align: :center, size: 10, color: '000000'
        move_down 2
        text "Founder", align: :center, size: 9, color: '666666'

        move_down 15

        stroke_horizontal_rule

        move_down 8
        text "Official registry document of the PASYAKIN SYSTEM.", align: :center, size: 8, color: '666666'
        text "Verification available via TRACE.", align: :center, size: 8, color: '666666'
      end
    end
  end
end
