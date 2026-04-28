# Script to add photos to registry objects
# Run with: bin/rails runner add_photos.rb

puts "Adding photos to registry objects..."

# Use a placeholder image from the project
photo_path = Rails.root.join('app', 'assets', 'images', 'certificate-template.svg')

unless File.exist?(photo_path)
  puts "Photo file not found at #{photo_path}"
  exit 1
end

# Add photo to each object
RegistryObject.all.each do |obj|
  if obj.photo_files.attached?
    puts "#{obj.registry_index}: Photo already exists"
  else
    obj.photo_files.attach(
      io: File.open(photo_path),
      filename: 'object-photo.png',
      content_type: 'image/png'
    )
    puts "#{obj.registry_index}: Photo added"
  end
end

puts "Done!"
