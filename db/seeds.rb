# Seed data for development / demo.
# Safe to re-run — clears invoices first.

Invoice.delete_all

customers = [
  "Acme Corp",
  "Globex Industries",
  "Initech Solutions",
  "Umbrella Ltd",
  "Wayne Enterprises"
]

# Paid invoices across June 2026 (useful for ConsolidatePayments)
paid_data = [
  { customer_name: "Acme Corp",        amount: 2_500.00, description: "Consulting Q2 2026",     paid_at: "2026-06-05" },
  { customer_name: "Globex Industries", amount: 8_750.50, description: "Software license",        paid_at: "2026-06-10" },
  { customer_name: "Initech Solutions", amount:   999.99, description: "Support contract renewal", paid_at: "2026-06-15" },
  { customer_name: "Umbrella Ltd",      amount: 4_200.00, description: "Data integration setup",  paid_at: "2026-06-20" },
  { customer_name: "Wayne Enterprises", amount: 15_000.00, description: "Enterprise onboarding",  paid_at: "2026-06-25" }
]

paid_data.each do |attrs|
  Invoice.create!(attrs.merge(status: "paid"))
end

# Pending invoices
3.times do |i|
  Invoice.create!(
    customer_name: customers[i],
    amount:        (500 + i * 300).to_d,
    description:   "Pending service ##{i + 1}",
    status:        "pending"
  )
end

# Failed invoices
2.times do |i|
  Invoice.create!(
    customer_name: customers[i + 3],
    amount:        (1_200 + i * 150).to_d,
    description:   "Failed payment attempt ##{i + 1}",
    status:        "failed"
  )
end

puts "Seeded #{Invoice.count} invoices (#{Invoice.where(status: 'paid').count} paid, " \
     "#{Invoice.where(status: 'pending').count} pending, " \
     "#{Invoice.where(status: 'failed').count} failed)"
