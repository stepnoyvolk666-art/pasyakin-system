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
    Prawn::Document.new(page_size: "A4", page_layout: :portrait, margin: 50) do |pdf|
      # Use SVG template as background
      svg_path = Rails.root.join("app/assets/images/certificate-template.svg")
      
      # Render SVG as background
      pdf.svg File.read(svg_path), 
              position: :center, 
              vposition: :center,
              width: 500,
              height: 700
      
      # Add dynamic text on top
      pdf.font "Helvetica"
      
      # Certificate data overlay
      pdf.float do
        pdf.bounding_box([50, 650], width: 500, height: 100) do
          pdf.text @object.registry_index, 
                   align: :center, 
                   size: 16, 
                   style: :bold,
                   color: "000000"
        end
        
        pdf.bounding_box([50, 550], width: 500, height: 60) do
          pdf.text @object.name, 
                   align: :center, 
                   size: 20, 
                   style: :bold,
                   color: "000000"
        end
        
        master_name = @object.master&.name || "Unknown Master"
        pdf.bounding_box([50, 500], width: 500, height: 40) do
          pdf.text "Master: #{master_name}", 
                   align: :center, 
                   size: 14,
                   color: "333333"
        end
        
        pdf.bounding_box([50, 460], width: 500, height: 40) do
          pdf.text "#{@object.origin || 'Unknown'} • #{@object.material || 'Unknown'}", 
                   align: :center, 
                   size: 12,
                   color: "666666"
        end
        
        pdf.bounding_box([50, 420], width: 500, height: 40) do
          pdf.text "Year: #{@object.year} • Series: #{@object.series}", 
                   align: :center, 
                   size: 12,
                   color: "666666"
        end
        
        verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
        pdf.bounding_box([50, 380], width: 500, height: 40) do
          pdf.text "Verified: #{verification_date}", 
                   align: :center, 
                   size: 11,
                   color: "666666"
        end
        
        # QR Code
        qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
        qr = RQRCode::QRCode.new(qr_url)
        qr_svg = qr.as_svg(module_size: 3, color: "000", fill: "ffffff")
        
        # Save QR SVG to temp and render
        require 'tempfile'
        Tempfile.create(['qr', '.svg']) do |f|
          f.write(qr_svg)
          f.close
          pdf.svg File.read(f.path), 
                  width: 80, 
                  height: 80, 
                  position: :center,
                  top: 250
        end
        
        pdf.bounding_box([50, 230], width: 500, height: 30) do
          pdf.text "Scan to verify", 
                   align: :center, 
                   size: 9,
                   color: "999999"
        end
      end
    end
  end

  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end
end
