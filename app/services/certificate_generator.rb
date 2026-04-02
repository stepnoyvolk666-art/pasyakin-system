# frozen_string_literal: true

require "nokogiri"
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
      
      # Parse SVG and replace placeholder text
      doc = Nokogiri::XML(svg_content)
      
      # Replace placeholders with actual data
      replace_text(doc, "registry-index", @object.registry_index)
      replace_text(doc, "object-name", @object.name)
      replace_text(doc, "master-name", get_master_name(@object.master))
      replace_text(doc, "origin", @object.origin || "")
      replace_text(doc, "material", @object.material || "")
      replace_text(doc, "year", @object.year.to_s)
      replace_text(doc, "series", @object.series || "")
      
      verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
      replace_text(doc, "verification-date", verification_date)
      replace_text(doc, "certificate-date", Time.current.strftime("%d %B %Y"))
      
      # Generate QR code and embed
      qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
      qr_svg = generate_qr_svg(qr_url)
      replace_qr_code(doc, qr_svg)
      
      # Render SVG to PDF
      pdf.svg doc.to_xml, width: 595, height: 842
    end
  end

  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end

  private

  def get_master_name(master)
    return "Unknown" unless master
    
    # Try different attribute names
    master.name || 
    master.try(:workshop_name) || 
    master.try(:company) || 
    "Master"
  end

  def replace_text(doc, element_id, text)
    # Try to find text elements by ID or class
    elements = doc.css("[id*='#{element_id}'], [class*='#{element_id}']")
    elements.each do |el|
      # Find text node and replace
      text_node = el.children.find { |c| c.text? }
      if text_node
        text_node.content = text
      else
        el.content = text
      end
    end
  end

  def replace_qr_code(doc, qr_svg)
    # Find QR placeholder
    qr_group = doc.at_css("[id*='qr-code'], [id*='QRCode'], g[id*='qr']")
    if qr_group
      qr_group.remove
    end
  end

  def generate_qr_svg(url)
    qr = RQRCode::QRCode.new(url)
    qr.as_svg(
      module_size: 4,
      color: "000000",
      fill: "ffffff",
      standalone: true
    )
  end
end
