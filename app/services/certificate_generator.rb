# frozen_string_literal: true

require "nokogiri"

class CertificateGenerator
  BASE_DOMAIN = ENV.fetch("BASE_DOMAIN", "https://pasyakin-system.stepnoy-volk.ru")

  def initialize(object, trace)
    @object = object
    @trace = trace
  end

  def generate_pdf
    # Load SVG template
    svg_path = Rails.root.join("app/assets/images/certificate-template.svg")
    svg_content = File.read(svg_path)
    
    # Parse SVG and replace placeholder text
    doc = Nokogiri::XML(svg_content)
    
    # Replace placeholders with actual data
    replace_text(doc, "registry-index", @object.registry_index)
    replace_text(doc, "object-name", @object.name)
    replace_text(doc, "master-name", @object.master.name)
    replace_text(doc, "origin", @object.origin)
    replace_text(doc, "material", @object.material)
    replace_text(doc, "year", @object.year.to_s)
    replace_text(doc, "series", @object.series)
    
    verification_date = @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")
    replace_text(doc, "verification-date", verification_date)
    replace_text(doc, "certificate-date", Time.current.strftime("%d %B %Y"))
    
    # Generate QR code and embed as base64
    qr_url = "#{BASE_DOMAIN}/trace/#{@object.registry_index}"
    qr_svg = generate_qr_svg(qr_url)
    replace_qr_code(doc, qr_svg)
    
    # Return as PDF using prawn-svg
    require "prawn"
    require "prawn-svg"
    
    Prawn::Document.new(page_size: "A4", page_layout: :portrait, margin: 0) do |pdf|
      pdf.svg doc.to_xml, width: pdf.page.width, height: pdf.page.height
    end
  end

  def save_pdf(file_path)
    pdf = generate_pdf
    File.write(file_path, pdf.render)
    file_path
  end

  private

  def replace_text(doc, element_id, text)
    # Try different SVG text element selectors
    elements = doc.css("[id$='#{element_id}'], [id*='#{element_id}']")
    elements.each do |el|
      # Replace text content
      if el.children.any? { |c| c.text? }
        el.children.first.content = text
      else
        el.content = text
      end
    end
  end

  def replace_qr_code(doc, qr_svg)
    # Find QR code placeholder element
    qr_placeholder = doc.at_css("[id*='qr-code'], [id*='QR']")
    if qr_placeholder
      # Parse QR SVG and extract path data
      qr_doc = Nokogiri::XML(qr_svg)
      qr_placeholder.replace(qr_doc.root)
    end
  end

  def generate_qr_svg(url)
    require "rqrcode"
    qr = RQRCode::QRCode.new(url)
    qr.as_svg(
      module_size: 4,
      color: "000000",
      fill: "ffffff",
      standalone: true
    )
  end
end
