module Soap
  module Operations
    # Returns status, amount, and customer_name for a given invoice_id.
    #
    # Required params: invoice_id
    class CheckPaymentStatus
      def initialize(params)
        @params = params
      end

      def call
        id      = @params["invoice_id"].presence || raise(ArgumentError, "invoice_id is required")
        invoice = Invoice.find_by(id: id.to_i)

        raise ArgumentError, "Invoice not found: #{id}" unless invoice

        {
          invoice_id:    invoice.id,
          status:        invoice.status,
          amount:        invoice.amount.to_s("F"),
          customer_name: invoice.customer_name
        }
      end
    end
  end
end
