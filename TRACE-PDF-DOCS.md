# TRACE PDF Certificate - Documentation
# ======================================

## ✅ PDF Certificate Generation

The TRACE API endpoint now supports PDF certificate generation for verified objects.

## Endpoints

### 1. JSON Response (default)
```bash
curl "https://pasyakin-system.stepnoy-volk.ru/api/trace?index=VIA.IT.II.210-0871"
```

**Response:**
```json
{
  "status": "APPROVED",
  "object": "Chapel Bench",
  "master": "Giovanni Sbilletti",
  "registry": "COLLECTA",
  "date": "31 March 2026",
  "certificate_pdf_url": "https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=VIA.IT.II.210-0871"
}
```

### 2. PDF Certificate
```bash
curl "https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=VIA.IT.II.210-0871" \
  -o certificate.pdf
```

**Or open in browser:**
```
https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=VIA.IT.II.210-0871
```

## PDF Certificate Content

The generated PDF certificate includes:

- **Header:** PASYAKIN SYSTEM logo and title
- **Status Badge:** APPROVED status
- **Object Details Table:**
  - Object name
  - Registry index
  - Master name
  - Origin
  - Material
  - Year
  - Series
  - Verified date
  - Certificate date
- **Verification Code:** Registry index as unique code
- **Verification URL:** Link to TRACE verification page
- **Page Numbers:** Footer with pagination

## Example Usage

### Download certificate with curl
```bash
curl -L "https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=VIA.IT.II.210-0871" \
  -o chapel-bench-certificate.pdf
```

### Open in browser
Simply navigate to:
```
https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=VIA.IT.II.210-0871
```

### From TRACE UI
1. Go to https://pasyakin-system.stepnoy-volk.ru/trace
2. Enter registry index: `VIA.IT.II.210-0871`
3. Click "Verify"
4. Click "Download Certificate" button in results

## Error Cases

### Not Found
```bash
curl "https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=INVALID123"
# Redirects to TRACE page with "Object not found" alert
```

### JSON with PDF URL
```bash
curl "https://pasyakin-system.stepnoy-volk.ru/api/trace?index=VIA.IT.II.210-0871" | \
  jq '.certificate_pdf_url'
# Returns: "https://pasyakin-system.stepnoy-volk.ru/api/trace.pdf?index=VIA.IT.II.210-0871"
```

## Technical Details

- **PDF Library:** Prawn (prawn, prawn-table gems)
- **Page Size:** A4 Portrait
- **File Size:** ~5-6 KB per certificate
- **Generation Time:** < 1 second
- **Version:** v1.3.1+

## Certificate Generator Service

Located at: `app/services/certificate_generator.rb`

```ruby
# Usage example
object = RegistryObject.find_by(registry_index: "VIA.IT.II.210-0871")
trace = object.trace || object.create_trace(status: 'APPROVED')
pdf = CertificateGenerator.new(object, trace).generate_pdf
send_data pdf.render, filename: "certificate-#{object.registry_index}.pdf"
```

---

**Version:** v1.3.1  
**Last Updated:** 2026-04-01
