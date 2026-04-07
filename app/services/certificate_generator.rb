# frozen_string_literal: true

class CertificateGenerator
  require 'prawn'
  require 'prawn-svg'
  require 'rqrcode'

  LOGO_SVG = <<~SVG
    <svg viewBox="0 0 339 324" fill="none" xmlns="http://www.w3.org/2000/svg">
      <path d="M71 166.419L136 231.419M259.5 92.5002L119.095 231" stroke="#919190" stroke-width="25"/>
      <text x="104" y="287" font-family="Helvetica" font-size="14" fill="#919190">PASYAKIN</text>
    </svg>
  SVG

  def initialize(registry_object)
    @object = registry_object
  end

  def generate_pdf
    Prawn::Document.new(page_size: 'A4', margin: 50) do
      # Background
      fill_color 'f5f5f3'
      fill_rectangle [0, cursor], bounds.width, bounds.height

      # Header
      move_down 20
      svg LOGO_SVG, width: 80, at: [bounds.width / 2 - 40, cursor - 40]

      move_down 50
      text "PASYAKIN SYSTEM", align: :center, size: 18, style: :bold, color: '6b6b6b'
      move_down 5
      text "House of Masters", align: :center, size: 14, color: '999999'

      move_down 30
      stroke_horizontal_rule 'cccccc'

      # Title
      move_down 30
      text "REGISTRY CERTIFICATE", align: :center, size: 22, style: :bold, color: '555555'
      move_down 5
      text "OF AUTHENTICITY", align: :center, size: 16, color: '555555'

      move_down 20
      stroke_horizontal_rule 'cccccc'

      # Description
      move_down 20
      text "This document certifies that the object listed below is officially", align: :center, size: 12, color: '999999'
      text "recorded in the PASYAKIN SYSTEM registry.", align: :center, size: 12, color: '999999'

      move_down 20
      stroke_horizontal_rule 'cccccc'

      # Info table
      move_down 20
      info_data = [
        ["Registry Number", @object.registry_index],
        ["Object", @object.name],
        ["Master", "#{@object.master.name}\n#{@object.master.company || ''}"],
        ["Country of Origin", @object.origin],
        ["Material", @object.material],
        ["Year", @object.year.to_s],
        ["Series", @object.series],
        ["Registry Status", "APPROVED"],
        ["Date of Registration", @object.reviewed_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")]
      ]

      info_data.each do |label, value|
        move_down 10
        table([[
          { content: label, font_style: :normal, size: 11, text_color: '666666', width: 200 },
          { content: value, font_style: :bold, size: 14, text_color: '333333' }
        ]]) do
          self.header = false
          self.cell_style = { border_width: 0, padding: [5, 10] }
          self.row_colors = ['f5f5f5']
        end
        stroke_horizontal_rule 'dddddd'
      end

      # Verification section
      move_down 30
      text "Online Verification", align: :center, size: 11, color: '666666'
      move_down 5
      text "pasyakinsystem.com/trace/#{@object.registry_index}", align: :center, size: 11, color: '999999'

      # Barcode placeholder
      move_down 15
      50.times do |i|
        x = 50 + (i * 4)
        stroke_color '999999'
        stroke_vertical_line cursor, cursor - 30, at: x
      end

      # Signature section
      move_down 40
      text "_________________________", align: :center, size: 12, color: 'cccccc'
      move_down 10
      text "PASYAKIN SYSTEM", align: :center, size: 13, color: '666666'
      move_down 5
      text "Strategic Advisor · Compliance & Risk", align: :center, size: 11, color: '999999'

      # Footer
      move_down 40
      stroke_horizontal_rule 'cccccc'
      move_down 10
      text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", align: :center, size: 9, color: 'bbbbbb'
    end
  end
end
