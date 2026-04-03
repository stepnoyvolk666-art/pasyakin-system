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
    # A4 landscape: 841.89 x 595.28 points
    Prawn::Document.new(page_size: "A4", page_layout: :landscape, margin: 0) do |pdf|
      page_width = 841.89
      page_height = 595.28

      # Load and embed the SVG template as background
      svg_path = Rails.root.join("app/assets/images/certificate-template.svg")
      svg_content = File.read(svg_path)

      # Render SVG template to fill the page with timeout settings
      begin
        pdf.svg svg_content, at: [0, page_height], width: page_width, height: page_height,
              enable_web_requests: false, allow_web_requests: false
      rescue => e
        Rails.logger.warn "SVG render failed: #{e.message}, continuing without background"
      end

      # Add dynamic text data over the SVG template
      # Registry Index (top right area)
      pdf.font "Helvetica", size: 11
      pdf.text_box @object.registry_index,
        at: [650, 560],
        width: 160,
        align: :right,
        color: "333333"

      # Object Name (center, large)
      pdf.font "Helvetica", size: 18, style: :bold
      pdf.text_box @object.name,
        at: [100, 420],
        width: 640,
        align: :center,
        color: "000000"

      # Master Name
      pdf.font "Helvetica", size: 14
      pdf.text_box "Master: #{@object.master&.name || 'Unknown'}",
        at: [100, 380],
        width: 640,
        align: :center,
        color: "333333"

      # Origin & Material
      pdf.font "Helvetica", size: 11
      pdf.text_box "#{@object.origin || 'Unknown'} • #{@object.material || 'Unknown'}",
        at: [100, 355],
        width: 640,
        align: :center,
        color: "666666"

      # Year & Series
      pdf.text_box "Year: #{@object.year || 'N/A'} • Series: #{@object.series || 'N/A'}",
        at: [100, 335],
        width: 640,
        align: :center,
        color: "666666"

      # Registry Index label and value (large, center)
      pdf.font "Helvetica", size: 14, style: :bold
      pdf.text_box "REGISTRY INDEX",
        at: [100, 290],
        width: 640,
        align: :center,
        color: "999999"

      pdf.font "Helvetica", size: 18, style: :bold
      pdf.text_box @object.registry_index,
        at: [100, 265],
        width: 640,
        align: :center,
        color: "000000"

      # Verification Date
      pdf.font "Helvetica", size: 10
      verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
      pdf.text_box "Verified: #{verification_date}",
        at: [100, 235],
        width: 640,
        align: :center,
        color: "666666"

      # QR Code - positioned on the right side
      qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
      qr = RQRCode::QRCode.new(qr_url)
      qr_svg = qr.as_svg(module_size: 4, color: "000", fill: "ffffff")

      # Save QR SVG to temp and render
      require 'tempfile'
      Tempfile.create(['qr', '.svg']) do |f|
        f.write(qr_svg)
        f.close
        pdf.svg File.read(f.path),
                at: [680, 200],
                width: 120,
                height: 120
      end

      # QR Label - positioned below QR code, not overlapping
      pdf.font "Helvetica", size: 8
      pdf.text_box "Scan to verify",
        at: [680, 175],
        width: 120,
        align: :center,
        color: "999999"

      # Footer - centered at bottom, away from QR code
      pdf.font "Helvetica", size: 7
      pdf.text_box "© #{Time.current.year} PASYAKIN SYSTEM. All rights reserved.",
        at: [100, 50],
        width: 500,
        align: :center,
        color: "999999"
    end
  end

  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end
end
