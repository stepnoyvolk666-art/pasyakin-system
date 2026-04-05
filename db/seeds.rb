# PASYAKIN SYSTEM - Database Seeding
# Run with: bin/rails db:seed

puts "Creating admin user..."

admin = AdminUser.find_or_create_by!(email: 'admin@pasyakin.system') do |u|
  u.password = 'PasyakinAdmin2026!'
  u.password_confirmation = 'PasyakinAdmin2026!'
end

puts "Admin user: #{admin.email} / PasyakinAdmin2026!"
puts "Admin panel: /admin"

puts "Creating masters..."

# Create test masters
master1 = Master.find_or_create_by!(email: 'giovanni@sbilletti.com') do |m|
  m.name = 'Giovanni Sbilletti'
  m.workshop_name = 'Sbilletti Workshop'
  m.password = 'password123'
  m.password_confirmation = 'password123'
end

master2 = Master.find_or_create_by!(email: 'hiroshi@tanaka.jp') do |m|
  m.name = 'Hiroshi Tanaka'
  m.workshop_name = 'Tanaka Tea Ceremonies'
  m.password = 'password123'
  m.password_confirmation = 'password123'
end

master3 = Master.find_or_create_by!(email: 'marie@dubois.fr') do |m|
  m.name = 'Marie Dubois'
  m.workshop_name = 'Dubois Antiquities'
  m.password = 'password123'
  m.password_confirmation = 'password123'
end

puts "Created #{Master.count} masters."

puts "Creating registry objects..."

# Create test registry objects
objects = [
  {
    name: 'Chapel Bench',
    registry_index: 'VIA.IT.II.210-0871',
    unique_code: '2026A1B2C3D4',
    master: master1,
    origin: 'Italy',
    material: 'Wood, Tempera',
    year: 2024,
    series: 'VIA'
  },
  {
    name: 'Tea Ceremony Set',
    registry_index: 'VIA.JP.ARTE.002',
    unique_code: '2026E5F6G7H8',
    master: master2,
    origin: 'Japan',
    material: 'Ceramic, Bamboo',
    year: 2024,
    series: 'ARTE'
  },
  {
    name: 'Ancient Vessel',
    registry_index: 'COLLECTA.FR.003',
    unique_code: '2026I9J0K1L2',
    master: master3,
    origin: 'France',
    material: 'Bronze',
    year: 2024,
    series: 'COLLECTA'
  },
  {
    name: 'Meditation Bell',
    registry_index: 'VIA.JP.TRACE.004',
    unique_code: '2026M3N4O5P6',
    master: master2,
    origin: 'Japan',
    material: 'Bronze, Wood',
    year: 2024,
    series: 'VIA'
  },
  {
    name: 'Illuminated Manuscript',
    registry_index: 'ARTE.IT.005',
    unique_code: '2026Q7R8S9T0',
    master: master1,
    origin: 'Italy',
    material: 'Parchment, Gold Leaf',
    year: 2024,
    series: 'ARTE'
  },
  {
    name: 'Roman Amphora',
    registry_index: 'COLLECTA.GR.006',
    unique_code: '2026U1V2W3X4',
    master: master3,
    origin: 'Greece',
    material: 'Terracotta',
    year: 2024,
    series: 'COLLECTA'
  }
]

objects.each do |obj_data|
  object = RegistryObject.find_or_create_by!(registry_index: obj_data[:registry_index]) do |o|
    o.name = obj_data[:name]
    o.unique_code = obj_data[:unique_code]
    o.master = obj_data[:master]
    o.origin = obj_data[:origin]
    o.material = obj_data[:material]
    o.year = obj_data[:year]
    o.series = obj_data[:series]
  end
  
  # Create trace for each object
  Trace.find_or_create_by!(registry_object: object) do |t|
    t.registry_index = object.registry_index
    t.status = ['APPROVED', 'CONFIRMED', 'PENDING'].sample
    t.verified_at = Time.current
  end
end

puts "Created #{RegistryObject.count} registry objects."
puts "Created #{Trace.count} traces."
puts "Seeding completed!"
