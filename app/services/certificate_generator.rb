# frozen_string_literal: true

class CertificateGenerator
  require 'prawn'
  require 'prawn-svg'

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

      # Content area with padding
      bounding_box([50, cursor - 40], width: bounds.width - 100, height: bounds.height - 80) do
        # Header
        move_down 10
        text "PASYAKIN SYSTEM", align: :center, size: 18, style: :bold, color: '6b6b6b', letter_spacing: 2
        move_down 4
        text "House of Masters", align: :center, size: 14, color: '999999', letter_spacing: 1

        move_down 15
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # Title
        move_down 15
        text "REGISTRY CERTIFICATE", align: :center, size: 22, style: :bold, color: '555555', letter_spacing: 3
        move_down 4
        text "OF AUTHENTICITY", align: :center, size: 16, color: '555555', letter_spacing: 2

        move_down 12
        stroke_horizontal_rule

        # Description
        move_down 12
        text "This document certifies that the object listed below is officially", align: :center, size: 12, color: '999999'
        move_down 2
        text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 12, color: '999999'

        move_down 12
        stroke_horizontal_rule

        # Info rows
        move_down 12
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
          text "#{label}:", size: 11, style: :normal, color: '666666', letter_spacing: 1
          move_down 2
          text value.to_s, size: 14, style: :bold, color: '333333'
          move_down 5
          stroke_color 'dddddd'
          stroke_horizontal_rule
          move_down 3
          stroke_color 'cccccc'
        end

        # Verification section
        move_down 12
        text "Online Verification", align: :center, size: 11, color: '666666', letter_spacing: 1
        move_down 4
        text "pasyakinsystem.com/trace/#{obj.registry_index}", align: :center, size: 11, color: '999999'

        # Barcode
        move_down 10
        50.times do |i|
          x = i * 4
          stroke_color '999999'
          stroke_vertical_line cursor, cursor - 6, at: x
        end

        # Signature
        move_down 25
        text "_________________________", align: :center, size: 12, color: 'cccccc'
        move_down 8
        text "PASYAKIN SYSTEM", align: :center, size: 13, color: '666666'
        move_down 4
        text "Strategic Advisor · Compliance & Risk", align: :center, size: 11, color: '999999'

        # Footer line
        move_down 20
        stroke_color 'cccccc'
        stroke_horizontal_rule

        # Logo at bottom
        move_down 10
        begin
          svg LOGO_SVG, width: 120, at: [bounds.width / 2 - 60, cursor - 60]
        rescue
          # Fallback if SVG fails
          text "PASYAKIN SYSTEM", align: :center, size: 14, color: '919190'
        end

        # Footer text
        move_down 10
        text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 9, color: 'bbbbbb', letter_spacing: 0.5
      end
    end
  end
end
