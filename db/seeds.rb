# Seed data for PASYAKIN SYSTEM

# Create test master
master = Master.find_or_create_by!(email: 'master@example.com') do |m|
  m.name = 'Giovanni Sbilletti'
  m.company = 'Arte Italiana Workshop'
  m.password = 'password123'
  m.password_confirmation = 'password123'
end

puts "Created master: #{master.email}"

# Create test registry objects
objects = [
  {
    name: 'Chapel Bench',
    registry_index: 'VIA.IT.II.210-0871',
    origin: 'Italy',
    material: 'Walnut',
    year: 2024,
    series: 'COLLECTA',
    photo: ''
  },
  {
    name: 'Cathedral Chair',
    registry_index: 'ARTE.FR.21.001-234',
    origin: 'France',
    material: 'Oak, Gold Leaf',
    year: 2023,
    series: 'ARTE',
    photo: ''
  },
  {
    name: 'Monastery Table',
    registry_index: 'PROBATUM.ES.2024.0042',
    origin: 'Spain',
    material: 'Pine, Iron',
    year: 2024,
    series: 'PROBATUM',
    photo: ''
  }
]

objects.each do |attrs|
  obj = master.registry_objects.find_or_create_by!(registry_index: attrs[:registry_index]) do |o|
    o.name = attrs[:name]
    o.origin = attrs[:origin]
    o.material = attrs[:material]
    o.year = attrs[:year]
    o.series = attrs[:series]
    o.photo = attrs[:photo]
  end
  
  # Create TRACE record
  obj.create_trace(status: 'APPROVED') if obj.trace.blank?
  
  puts "Created object: #{obj.registry_index} - #{obj.name}"
end

puts "\n✅ Seed completed!"
puts "\nTest credentials:"
puts "  Email: master@example.com"
puts "  Password: password123"
AdminUser.create!(email: 'admin@example.com', password: 'password', password_confirmation: 'password') if Rails.env.development?