# frozen_string_literal: true

require "prawn"
require "prawn-svg"
require "rqrcode"

class CertificateGenerator
  BASE_DOMAIN = ENV.fetch("BASE_DOMAIN", "https://pasyakin-system.stepnoy-volk.ru")

  def initialize(object, trace)
    @object = object
    @trace = trace
  end

  def generate_pdf
    Prawn::Document.new(page_size: "A4", page_layout: :portrait, margin: 0) do |pdf|
      # Load SVG template
      svg_path = Rails.root.join("app/assets/images/certificate-template.svg")
      svg_content = File.read(svg_path)
      
      # Render SVG as full page background
      pdf.svg svg_content, 
              at: [0, pdf.page.height],
              width: pdf.page.width,
              height: pdf.page.height
      
      # Add dynamic text overlay
      pdf.font "Helvetica"
      
      # Certificate Number
      pdf.font_size 11
      pdf.text_box @object.registry_index, 
        at: [450, 750],
        width: 140,
        align: :right,
        color: "#333333"
      
      # Object Name (center, large)
      pdf.font_size 18
      pdf.font_style :bold
      pdf.text_box @object.name,
        at: [100, 520],
        width: 400,
        align: :center,
        color: "#000000"
      
      # Master Name
      pdf.font_size 14
      pdf.font_style :normal
      master_name = @object.master&.name || "Unknown Master"
      pdf.text_box "Master: #{master_name}",
        at: [100, 470],
        width: 400,
        align: :center,
        color: "#333333"
      
      # Origin & Material
      pdf.font_size 11
      origin = @object.origin || "Unknown"
      material = @object.material || "Unknown"
      pdf.text_box "#{origin} • #{material}",
        at: [100, 440],
        width: 400,
        align: :center,
        color: "#666666"
      
      # Year & Series
      pdf.font_size 11
      year = @object.year || "N/A"
      series = @object.series || "N/A"
      pdf.text_box "Year: #{year} • Series: #{series}",
        at: [100, 415],
        width: 400,
        align: :center,
        color: "#666666"
      
      # Registry Index label
      pdf.font_size 14
      pdf.font_style :bold
      pdf.text_box "REGISTRY INDEX",
        at: [100, 360],
        width: 400,
        align: :center,
        color: "#999999"
      
      # Registry Index value (large)
      pdf.font_size 18
      pdf.text_box @object.registry_index,
        at: [100, 330],
        width: 400,
        align: :center,
        color: "#000000"
      
      # Verification Date
      pdf.font_size 10
      verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
      pdf.text_box "Verified: #{verification_date}",
        at: [100, 290],
        width: 400,
        align: :center,
        color: "#666666"
      
      # QR Code
      qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
      qr = RQRCode::QRCode.new(qr_url)
      qr_svg = qr.as_svg(module_size: 4, color: "000", fill: "ffffff")
      
      # Save QR SVG to temp and render
      require 'tempfile'
      Tempfile.create(['qr', '.svg']) do |f|
        f.write(qr_svg)
        f.close
        pdf.svg File.read(f.path), 
                at: [250, 150],
                width: 100,
                height: 100
      end
      
      # QR Label
      pdf.font_size 8
      pdf.text_box "Scan to verify",
        at: [250, 135],
        width: 100,
        align: :center,
        color: "#999999"
      
      # Footer
      pdf.font_size 7
      pdf.text_box "PASYAKIN SYSTEM • House of Masters",
        at: [100, 80],
        width: 400,
        align: :center,
        color: "#CCCCCC"
    end
  end

  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end
end
