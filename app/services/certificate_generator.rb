# frozen_string_literal: true

class CertificateGenerator
  require 'prawn'

  def initialize(registry_object)
    @object = registry_object
  end

  def generate_pdf
    obj = @object  # Сохраняем в локальную переменную для блока Prawn
    
    Prawn::Document.new(page_size: 'A4', margin: 50) do
      # Background
      fill_color 'f5f5f3'
      fill_rectangle [0, cursor], bounds.width, bounds.height

      # Header
      move_down 20
      text "PASYAKIN SYSTEM", align: :center, size: 18, style: :bold, color: '6b6b6b'
      move_down 5
      text "House of Masters", align: :center, size: 14, color: '999999'

      move_down 30
      stroke_horizontal_rule

      # Title
      move_down 30
      text "REGISTRY CERTIFICATE", align: :center, size: 22, style: :bold, color: '555555'
      move_down 5
      text "OF AUTHENTICITY", align: :center, size: 16, color: '555555'

      move_down 20
      stroke_horizontal_rule

      # Description
      move_down 20
      text "This document certifies that the object listed below is officially", align: :center, size: 12, color: '999999'
      text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 12, color: '999999'

      move_down 20
      stroke_horizontal_rule

      # Info
      move_down 20
      info_data = {
        "Registry Number" => obj.registry_index,
        "Object" => obj.name,
        "Master" => obj.master ? "#{obj.master.name}\n#{obj.master.company || ''}" : "Unknown",
        "Country of Origin" => obj.origin,
        "Material" => obj.material,
        "Year" => obj.year.to_s,
        "Series" => obj.series,
        "Registry Status" => "APPROVED",
        "Date of Registration" => obj.reviewed_at&.strftime("%d %B %Y") || obj.created_at.strftime("%d %B %Y")
      }

      info_data.each do |label, value|
        move_down 10
        text "#{label}:", size: 11, style: :bold, color: '666666'
        move_down 2
        text value.to_s, size: 14, style: :bold, color: '333333'
        stroke_horizontal_rule
      end

      # Verification section
      move_down 30
      text "Online Verification", align: :center, size: 11, color: '666666'
      move_down 5
      text "pasyakinsystem.com/trace/#{obj.registry_index}", align: :center, size: 11, color: '999999'

      # Signature section
      move_down 40
      text "_________________________", align: :center, size: 12, color: 'cccccc'
      move_down 10
      text "PASYAKIN SYSTEM", align: :center, size: 13, color: '666666'
      move_down 5
      text "Strategic Advisor · Compliance & Risk", align: :center, size: 11, color: '999999'

      # Footer
      move_down 40
      stroke_horizontal_rule
      move_down 10
      text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 9, color: 'bbbbbb'
    end
  end
end
