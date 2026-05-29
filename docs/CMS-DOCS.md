# PASYAKIN SYSTEM - CMS Documentation
# ====================================

## ✅ CMS Solutions Available

### 1. Masters Dashboard (Built-in)
**URL:** https://pasyakin-system.stepnoy-volk.ru/masters/login

**Test Credentials:**
- Email: master@example.com
- Password: password123

**Features:**
- ✅ Add new objects
- ✅ Edit existing objects
- ✅ Upload photo (URL)
- ✅ Specify materials
- ✅ Specify workshop (company)
- ✅ View all registered objects

### 2. Rails Console (Admin Access)

**Connect to console:**
```bash
kubectl run rails-console --rm -it --namespace pasyakin-system \
  --image=youdo.cr.cloud.ru/pasyakin-system:v1.2.0 \
  --env="DATABASE_URL=postgresql://pasyakin:pasyakin_preview_pwd@postgres:5432/pasyakin_system_production" \
  --env="REDIS_URL=redis://:pasyakin_redis_preview@redis:6379/0" \
  --restart=Never \
  -- bin/rails console
```

**Create admin master:**
```ruby
Master.create!(
  name: "Admin User",
  email: "admin@pasyakinsystem.com",
  password: "SecureAdminPassword123!",
  password_confirmation: "SecureAdminPassword123!",
  company: "PASYAKIN SYSTEM Admin"
)
```

**Manage objects:**
```ruby
# List all objects
RegistryObject.all.each do |obj|
  puts "#{obj.registry_index} - #{obj.name} (#{obj.master.name})"
end

# Create new object
master = Master.find_by(email: "admin@pasyakinsystem.com")
obj = master.registry_objects.create!(
  name: "New Object",
  registry_index: "TEST.2026.001",
  origin: "Italy",
  material: "Walnut",
  year: 2026,
  series: "COLLECTA",
  photo: "https://example.com/photo.jpg"
)

# Create TRACE record
obj.create_trace(status: 'APPROVED')

# Delete object
RegistryObject.find_by(registry_index: "TEST.2026.001").destroy
```

### 3. Direct Database Access

**Connect to PostgreSQL:**
```bash
kubectl exec -it -n pasyakin-system postgres-0 -- psql -U pasyakin -d pasyakin_system_production
```

**Useful queries:**
```sql
-- List all objects
SELECT ro.registry_index, ro.name, m.name as master, ro.origin, ro.year
FROM registry_objects ro
JOIN masters m ON ro.master_id = m.id
ORDER BY ro.created_at DESC;

-- List all masters
SELECT id, name, email, company FROM masters;

-- List all traces
SELECT registry_index, status, verified_at FROM traces;
```

### 4. Future CMS Integration

**Recommended CMS options:**
- **Sanity.io** - Headless CMS with GraphQL API
- **Strapi** - Self-hosted headless CMS
- **Contentful** - Cloud-based headless CMS

**Integration steps:**
1. Install CMS gem/npm package
2. Configure models/schemas
3. Set up webhooks for auto-publish
4. Connect to Rails via API

---

## 🔍 TRACE Verification

**Public URL:** https://pasyakin-system.stepnoy-volk.ru/trace

**API Endpoint:** GET https://pasyakin-system.stepnoy-volk.ru/api/trace?index={registry_index}

**Example:**
```bash
curl "https://pasyakin-system.stepnoy-volk.ru/api/trace?index=VIA.IT.II.210-0871"
```

**Response (Found):**
```json
{
  "status": "APPROVED",
  "object": "Chapel Bench",
  "master": "Giovanni Sbilletti",
  "registry": "COLLECTA",
  "date": "31 March 2026"
}
```

**Response (Not Found):**
```json
{
  "status": "NOT_FOUND",
  "message": "Запись не найдена. Предоставленный индекс не зарегистрирован."
}
```

---

## 📊 Current Data

**Test Objects:**
| Registry Index | Name | Master | Series |
|---------------|------|--------|--------|
| VIA.IT.II.210-0871 | Chapel Bench | Giovanni Sbilletti | COLLECTA |
| ARTE.FR.21.001-234 | Cathedral Chair | Giovanni Sbilletti | ARTE |
| PROBATUM.ES.2024.0042 | Monastery Table | Giovanni Sbilletti | PROBATUM |

---

**Version:** v1.2.0  
**Last Updated:** 2026-03-31
