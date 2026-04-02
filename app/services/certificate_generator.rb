# frozen_string_literal: true

require "prawn"
require "rqrcode"

class CertificateGenerator
  BASE_DOMAIN = ENV.fetch("BASE_DOMAIN", "https://pasyakin-system.stepnoy-volk.ru")

  def initialize(object, trace)
    @object = object
    @trace = trace
  end

  def generate_pdf
    Prawn::Document.new(page_size: "A4", page_layout: :portrait, margin: 50) do |pdf|
      # Border
      pdf.stroke_color "333333"
      pdf.line_width 3
      pdf.rectangle [pdf.bounds.left, pdf.bounds.top], pdf.bounds.width, pdf.bounds.height
      pdf.stroke
      
      pdf.stroke_color "666666"
      pdf.line_width 1
      pdf.rectangle [pdf.bounds.left + 5, pdf.bounds.top + 5], pdf.bounds.width - 10, pdf.bounds.height - 10
      pdf.stroke
      
      # Header
      pdf.move_down 30
      pdf.font_size 28
      pdf.font_style :bold
      pdf.text "PASYAKIN SYSTEM", align: :center, color: "000000"
      
      pdf.font_size 14
      pdf.font_style :normal
      pdf.text "House of Masters", align: :center, color: "666666"
      
      pdf.move_down 20
      pdf.font_size 18
      pdf.font_style :bold
      pdf.text "REGISTRY CERTIFICATE", align: :center, color: "000000"
      
      pdf.move_down 40
      
      # Certificate details
      pdf.font_size 11
      pdf.font_style :normal
      
      # Object Name
      pdf.font_size 16
      pdf.font_style :bold
      pdf.text "Object:", color: "333333"
      pdf.font_size 14
      pdf.font_style :normal
      pdf.text @object.name, color: "000000"
      pdf.move_down 20
      
      # Registry Index
      pdf.font_size 12
      pdf.font_style :bold
      pdf.text "Registry Index:", color: "333333"
      pdf.font_size 14
      pdf.font_style :normal
      pdf.text @object.registry_index, color: "000000"
      pdf.move_down 20
      
      # Master
      master_name = @object.master&.name || "Unknown Master"
      pdf.font_size 12
      pdf.font_style :bold
      pdf.text "Master:", color: "333333"
      pdf.font_size 14
      pdf.font_style :normal
      pdf.text master_name, color: "000000"
      pdf.move_down 20
      
      # Details grid
      pdf.font_size 11
      details = [
        ["Origin:", @object.origin || "Unknown"],
        ["Material:", @object.material || "Unknown"],
        ["Year:", @object.year.to_s],
        ["Series:", @object.series || "Unknown"]
      ]
      
      details.each do |label, value|
        pdf.font_style :bold
        pdf.text label, color: "333333"
        pdf.font_style :normal
        pdf.text value, color: "000000"
        pdf.move_down 15
      end
      
      # Verification Date
      pdf.move_down 10
      verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
      pdf.font_size 11
      pdf.font_style :bold
      pdf.text "Verified:", color: "333333"
      pdf.font_style :normal
      pdf.text verification_date, color: "000000"
      
      pdf.move_down 40
      
      # QR Code
      qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
      qr = RQRCode::QRCode.new(qr_url)
      
      # Generate QR as PNG and add to PDF
      require 'stringio'
      qr_png = qr.as_png(
        bit_depth: 1,
        border_modules: 4,
        color_mode: ChunkyPNG::COLOR_GRAYSCALE,
        color: "000000",
        fill: "ffffff",
        module_px_size: 6,
        resize_exactly_to: false
      )
      
      # Save QR to temp file
      require 'tempfile'
      Tempfile.create(['qr', '.png']) do |f|
        qr_png.save(f.path)
        pdf.image f.path, 
                  position: :center, 
                  width: 120
      end
      
      pdf.move_down 10
      pdf.font_size 9
      pdf.text "Scan to verify authenticity", align: :center, color: "666666"
      pdf.text qr_url, align: :center, color: "999999", size: 8
      
      # Footer
      pdf.move_down 30
      pdf.font_size 8
      pdf.text "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.", 
               align: :center, 
               color: "CCCCCC"
    end
  end

  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end
end
