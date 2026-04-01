class CertificateGenerator
  def initialize(object, trace)
    @object = object
    @trace = trace
  end

  def generate_pdf
    pdf = Prawn::Document.new(page_size: "A4", page_layout: :portrait)
    
    # Header
    pdf.font_size 24
    pdf.text "PASYAKIN SYSTEM", align: :center
    pdf.font_size 14
    pdf.text "REGISTRY CERTIFICATE", align: :center, style: :bold
    pdf.move_down 30
    
    # Status badge
    pdf.font_size 16
    pdf.text "Status: #{@trace.status}", align: :center, style: :bold
    pdf.move_down 30
    
    # Object details table
    pdf.font_size 12
    data = [
      ["OBJECT", @object.name],
      ["REGISTRY INDEX", @object.registry_index],
      ["MASTER", @object.master.name],
      ["ORIGIN", @object.origin],
      ["MATERIAL", @object.material],
      ["YEAR", @object.year.to_s],
      ["SERIES", @object.series],
      ["VERIFIED DATE", @trace.verified_at&.strftime("%d %B %Y") || @object.created_at.strftime("%d %B %Y")],
      ["CERTIFICATE DATE", Time.now.strftime("%d %B %Y")]
    ]
    
    pdf.table(data, 
      column_widths: [150, 300],
      cell_style: { 
        borders: [:bottom], 
        border_color: "CCCCCC",
        padding: 10
      },
      row_colors: ["FFFFFF", "F5F5F5"]
    ) do
      cells.borders = [:bottom]
      cells.border_width = 1
      cells.border_color = "CCCCCC"
    end
    
    pdf.move_down 50
    
    # QR Code placeholder (text representation)
    pdf.font_size 10
    pdf.text "Verification Code:", style: :bold
    pdf.move_down 5
    pdf.text @object.registry_index, font: "Courier", size: 14
    pdf.move_down 20
    pdf.text "Verify at: https://pasyakin-system.stepnoy-volk.ru/trace", size: 9
    
    # Footer
    pdf.number_pages "Page <page> of <total>", 
      at: [pdf.bounds.right - 100, 0],
      align: :right,
      size: 9
    
    pdf
  end
end
