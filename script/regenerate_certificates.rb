# Regenerate certificates for all approved objects
# Run with: bin/rails runner script/regenerate_certificates.rb

puts "Regenerating certificates for all approved objects..."

approved_objects = RegistryObject.approved.includes(:master)
count = 0

approved_objects.find_each do |object|
  begin
    generator = CertificateGenerator.new(object)
    pdf_data = generator.generate_pdf.render

    # Save to file for verification
    filename = Rails.root.join("tmp", "certificate-#{object.registry_index}.pdf")
    File.write(filename, pdf_data)

    count += 1
    puts "  ✓ #{object.registry_index} - #{object.name}"
  rescue => e
    puts "  ✗ #{object.registry_index} - #{e.message}"
  end
end

puts "\nDone! Generated #{count} certificates in tmp/ directory."
