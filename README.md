# Financial Transaction Service

A SOAP-based financial transaction service built with Ruby on Rails - simulating invoice creation and payment reconciliation workflows common in SaaS and financial management systems.

Built **without** third-party SOAP gems (the most popular one, `wash_out`, has been unmaintained since 2017 and is broken on Ruby 3.4+). The SOAP stack is hand-rolled using **Nokogiri**, giving full control over XML parsing, envelope building, and WSDL generation.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Ruby on Rails 8.1 (API mode) |
| Language | Ruby 3.4 |
| Database | PostgreSQL 18 |
| XML processing | Nokogiri (bundled with Rails) |
| SOAP client testing | SoapUI / Browser UI |

---

## SOAP Operations

The service exposes three operations at `POST /soap/endpoint`:

### `CreateInvoice`
Creates a new invoice record. Returns the generated `invoice_id`.

```xml
<fin:CreateInvoice>
  <fin:customer_name>Acme Corp</fin:customer_name>
  <fin:amount>1500.00</fin:amount>
  <fin:description>Consulting services Q3 2026</fin:description>
</fin:CreateInvoice>
```

### `CheckPaymentStatus`
Retrieves the status (`pending` / `paid` / `failed`), amount, and customer name for a given invoice.

```xml
<fin:CheckPaymentStatus>
  <fin:invoice_id>42</fin:invoice_id>
</fin:CheckPaymentStatus>
```

### `ConsolidatePayments`
Sums all paid invoices within a date range. Returns `total_amount` and `invoice_count`.

```xml
<fin:ConsolidatePayments>
  <fin:from_date>2026-06-01</fin:from_date>
  <fin:to_date>2026-06-30</fin:to_date>
</fin:ConsolidatePayments>
```

---

## Architecture

```
app/
├── controllers/
│   ├── soap_controller.rb       # POST /soap/endpoint - parse, dispatch, respond
│   ├── wsdl_controller.rb       # GET  /soap/wsdl    - serve WSDL
│   └── ui_controller.rb         # GET  /ui           - browser test UI
├── models/
│   └── invoice.rb
├── services/
│   └── soap/
│       ├── envelope_parser.rb   # Nokogiri: XML string → { operation, params }
│       ├── response_builder.rb  # Nokogiri: result hash → SOAP envelope XML
│       └── operations/
│           ├── create_invoice.rb
│           ├── check_payment_status.rb
│           └── consolidate_payments.rb
└── views/
    ├── ui/index.html.erb        # Single-page test UI
    └── wsdl/service.xml.erb     # WSDL definition
```

### XML Processing Pipeline

```
POST /soap/endpoint
      │
      ▼ raw XML body
 EnvelopeParser          - Nokogiri parses envelope → extracts operation name + params hash
      │
      ▼ { operation: "CreateInvoice", params: { "customer_name" => ... } }
 SoapController           - dispatches to matching service object via static lookup table
      │
      ▼ { invoice_id: 12 }
 ResponseBuilder          - Nokogiri::Builder constructs SOAP response envelope
      │
      ▼ XML string
 render xml: ...
```

**Why no `eval` / `constantize`?** The dispatch table is a frozen constant hash - clients cannot call arbitrary classes regardless of what operation name they send.

---

## Getting Started

### Prerequisites
- Ruby 3.4+
- Rails 8.1+
- PostgreSQL 18+

### Setup

```bash
# Clone and install
git clone <repo-url>
cd finan-service
bundle install

# Database
rails db:create db:migrate db:seed

# Start server
rails server
```

### Seed Data
`db:seed` loads 10 invoices - 5 paid (June 2026), 3 pending, 2 failed - so `ConsolidatePayments` has meaningful data immediately.

---

## Testing

### Browser UI (quickest)

Open **http://localhost:3000/ui** - a single-page interface with forms for all three operations and a raw XML console.

### WSDL + SoapUI

1. Start the server
2. In SoapUI: **New SOAP Project** → import `http://localhost:3000/soap/wsdl`
3. SoapUI auto-generates request templates for all operations

### curl

```bash
# CreateInvoice
curl -X POST http://localhost:3000/soap/endpoint \
  -H "Content-Type: text/xml" \
  -d '<?xml version="1.0"?>
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/"
                  xmlns:fin="urn:FinancialService">
  <soapenv:Body>
    <fin:CreateInvoice>
      <fin:customer_name>Acme Corp</fin:customer_name>
      <fin:amount>1500.00</fin:amount>
      <fin:description>Consulting services</fin:description>
    </fin:CreateInvoice>
  </soapenv:Body>
</soapenv:Envelope>'

# ConsolidatePayments
curl -X POST http://localhost:3000/soap/endpoint \
  -H "Content-Type: text/xml" \
  -d '<?xml version="1.0"?>
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/"
                  xmlns:fin="urn:FinancialService">
  <soapenv:Body>
    <fin:ConsolidatePayments>
      <fin:from_date>2026-06-01</fin:from_date>
      <fin:to_date>2026-06-30</fin:to_date>
    </fin:ConsolidatePayments>
  </soapenv:Body>
</soapenv:Envelope>'
```

---

## API Reference

| Method | URL | Purpose |
|---|---|---|
| `POST` | `/soap/endpoint` | SOAP operations |
| `GET` | `/soap/wsdl` | WSDL definition |
| `GET` | `/ui` | Browser test interface |
| `GET` | `/up` | Health check |

### Error Handling

All errors return standard **SOAP Fault** envelopes - not JSON - to conform with the SOAP spec:

```xml
<soapenv:Fault>
  <soapenv:faultcode>soapenv:Client</soapenv:faultcode>
  <soapenv:faultstring>Invoice not found: 999</soapenv:faultstring>
</soapenv:Fault>
```

| Fault code | Trigger |
|---|---|
| `Client` | Validation error, missing params, invoice not found |
| `Server` | Unexpected internal error |

---

## Design Decisions

**No SOAP gem** - `wash_out` (the de-facto Rails SOAP gem) has been unmaintained since 2017, has open issues on both Ruby 3+ and Rails 7+, and carries `frozen string` bugs that break on Ruby 3.4. Rolling a custom stack with Nokogiri means zero extra dependencies and each layer is independently testable.

**Service objects** - each operation (`CreateInvoice`, `CheckPaymentStatus`, `ConsolidatePayments`) is a plain Ruby object with a single `#call` method. The controller only handles HTTP concerns; business logic lives in `app/services/soap/operations/`.

**Static dispatch table** - operation routing uses a frozen hash constant instead of dynamic `constantize`. This avoids a class of injection attacks where a crafted operation name could resolve to an unintended constant.

**`ActionController::Base` for WSDL/UI** - the WSDL and UI controllers inherit from `ActionController::Base` (not the API default) to access ActionView template rendering without making the entire app non-API.
