# frozen_string_literal: true

class CertificateGenerator
  require 'prawn'
  require 'prawn-svg'

  LOGO_SVG = <<~SVG
    <svg viewBox="0 0 339 324" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M71 166.419L136 231.419M259.5 92.5L119.095 231" stroke="#919190" stroke-width="25"/>
      <text x="104" y="287" font-family="Helvetica" font-size="14" fill="#919190">PASYAKIN</text>
    </svg>
  SVG

  def initialize(registry_object)
    @object = registry_object
  end

  def generate_pdf
    obj = @object

    Prawn::Document.new(page_size: 'A4', margin: 0) do
      # Background
      fill_color 'e8e8e8'
      fill_rectangle [0, cursor], bounds.width, bounds.height

      # Certificate container
      cert_width = 500
      cert_x = (bounds.width - cert_width) / 2
      cert_y = cursor - 40
      cert_height = 680

      fill_color 'f5f5f3'
      fill_rounded_rectangle [cert_x, cert_y], cert_width, cert_height, 0

      # Content area
      bounding_box([cert_x + 50, cert_y - 30], width: cert_width - 100, height: cert_height - 60) do
        # Header
        move_down 20
        text "PASYAKIN SYSTEM", align: :center, size: 18, style: :bold, color: '6b6b6b', letter_spacing: 2
        move_down 5
        text "House of Masters", align: :center, size: 14, color: '999999', letter_spacing: 1

        move_down 20
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # Title
        move_down 20
        text "REGISTRY CERTIFICATE", align: :center, size: 22, style: :bold, color: '555555', letter_spacing: 3
        move_down 5
        text "OF AUTHENTICITY", align: :center, size: 16, color: '555555', letter_spacing: 2

        move_down 15
        stroke_horizontal_rule

        # Description
        move_down 15
        text "This document certifies that the object listed below is officially", align: :center, size: 12, color: '999999'
        move_down 2
        text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 12, color: '999999'

        move_down 15
        stroke_horizontal_rule

        # Info rows
        move_down 15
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
          # Label
          text "#{label}:", size: 11, style: :normal, color: '666666', letter_spacing: 1
          move_down 2
          # Value
          text value.to_s, size: 14, style: :bold, color: '333333'
          move_down 6
          stroke_color 'dddddd'
          stroke_horizontal_rule
          move_down 4
          stroke_color 'cccccc'
        end

        # Verification section
        move_down 20
        text "Online Verification", align: :center, size: 11, color: '666666', letter_spacing: 1
        move_down 5
        text "pasyakinsystem.com/trace/#{obj.registry_index}", align: :center, size: 11, color: '999999'

        # Barcode
        move_down 15
        50.times do |i|
          x = i * 4
          stroke_color '999999'
          stroke_vertical_line cursor, cursor - 8, at: x
        end

        # Signature
        move_down 40
        text "_________________________", align: :center, size: 12, color: 'cccccc'
        move_down 10
        text "PASYAKIN SYSTEM", align: :center, size: 13, color: '666666'
        move_down 5
        text "Strategic Advisor · Compliance & Risk", align: :center, size: 11, color: '999999'

        # Footer
        move_down 30
        stroke_color 'cccccc'
        stroke_horizontal_rule
        move_down 10
        text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 9, color: 'bbbbbb', letter_spacing: 0.5
      end
    end
  end
end
