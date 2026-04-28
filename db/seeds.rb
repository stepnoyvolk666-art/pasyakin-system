# PASYAKIN SYSTEM - Database Seeding
# Run with: bin/rails db:seed

puts "Creating admin user..."

admin = AdminUser.find_or_create_by!(email: 'admin@pasyakin.system') do |u|
  u.password = 'PasyakinAdmin2026!'
  u.password_confirmation = 'PasyakinAdmin2026!'
end

puts "Admin user: #{admin.email} / PasyakinAdmin2026!"
puts "Admin panel: /admin"

puts "Creating admin master..."

admin_master = Master.find_or_create_by!(email: 'admin@pasyakinsystem.com') do |m|
  m.name = 'System Administrator'
  m.location = 'Moscow'
  m.workshop_name = 'PASYAKIN SYSTEM'
  m.role = 'admin'
  m.password = 'AdminPass2026!'
  m.password_confirmation = 'AdminPass2026!'
end

puts "Admin master: #{admin_master.email} / AdminPass2026!"

puts "Creating masters..."

# Create test masters
master1 = Master.find_or_create_by!(email: 'giovanni@sbilletti.com') do |m|
  m.name = 'Giovanni Sbilletti'
  m.location = 'Italy'
  m.workshop_name = 'Sbilletti Workshop'
  m.role = 'master'
  m.password = 'password123'
  m.password_confirmation = 'password123'
end

master2 = Master.find_or_create_by!(email: 'hiroshi@tanaka.jp') do |m|
  m.name = 'Hiroshi Tanaka'
  m.location = 'Japan'
  m.workshop_name = 'Tanaka Tea Ceremonies'
  m.role = 'master'
  m.password = 'password123'
  m.password_confirmation = 'password123'
end

master3 = Master.find_or_create_by!(email: 'marie@dubois.fr') do |m|
  m.name = 'Marie Dubois'
  m.location = 'France'
  m.workshop_name = 'Dubois Antiquities'
  m.role = 'master'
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
    series: 'VIA',
    moderation_status: 'approved'
  },
  {
    name: 'Tea Ceremony Set',
    registry_index: 'VIA.JP.ARTE.002',
    unique_code: '2026E5F6G7H8',
    master: master2,
    origin: 'Japan',
    material: 'Ceramic, Bamboo',
    year: 2024,
    series: 'ARTE',
    moderation_status: 'approved'
  },
  {
    name: 'Ancient Vessel',
    registry_index: 'COLLECTA.FR.003',
    unique_code: '2026I9J0K1L2',
    master: master3,
    origin: 'France',
    material: 'Bronze',
    year: 2024,
    series: 'COLLECTA',
    moderation_status: 'approved'
  },
  {
    name: 'Meditation Bell',
    registry_index: 'VIA.JP.TRACE.004',
    unique_code: '2026M3N4O5P6',
    master: master2,
    origin: 'Japan',
    material: 'Bronze, Wood',
    year: 2024,
    series: 'VIA',
    moderation_status: 'pending_review'
  },
  {
    name: 'Illuminated Manuscript',
    registry_index: 'ARTE.IT.005',
    unique_code: '2026Q7R8S9T0',
    master: master1,
    origin: 'Italy',
    material: 'Parchment, Gold Leaf',
    year: 2024,
    series: 'ARTE',
    moderation_status: 'approved'
  },
  {
    name: 'Roman Amphora',
    registry_index: 'COLLECTA.GR.006',
    unique_code: '2026U1V2W3X4',
    master: master3,
    origin: 'Greece',
    material: 'Terracotta',
    year: 2024,
    series: 'COLLECTA',
    moderation_status: 'rejected',
    admin_comment: 'Please provide more detailed photos of the restoration work'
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
    o.moderation_status = obj_data[:moderation_status]
    o.admin_comment = obj_data[:admin_comment] if obj_data[:admin_comment].present?
    o.reviewed_by = admin_master.id if obj_data[:moderation_status] == 'approved'
    o.reviewed_at = Time.current if obj_data[:moderation_status] == 'approved'
  end

  # Create trace only for approved objects
  if object.approved?
    Trace.find_or_create_by!(registry_object: object) do |t|
      t.registry_index = object.registry_index
      t.status = 'APPROVED'
      t.verified_at = object.reviewed_at
    end
  end
end

puts "Created #{RegistryObject.count} registry objects."
puts "Created #{Trace.count} traces."
puts "Seeding completed!"
puts ""
puts "=== LOGIN CREDENTIALS ==="
puts "Admin Panel: admin@pasyakin.system / PasyakinAdmin2026!"
puts "Admin Master: admin@pasyakinsystem.com / AdminPass2026!"
puts "Master 1: giovanni@sbilletti.com / password123"
puts "Master 2: hiroshi@tanaka.jp / password123"
puts "Master 3: marie@dubois.fr / password123"
puts "========================="
