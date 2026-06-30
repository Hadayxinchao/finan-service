class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.string   :customer_name, null: false
      t.decimal  :amount,        null: false, precision: 15, scale: 2
      t.text     :description
      t.string   :status,        null: false, default: "pending"
      t.datetime :paid_at

      t.timestamps
    end

    add_index :invoices, :status
    add_index :invoices, :created_at
  end
end
