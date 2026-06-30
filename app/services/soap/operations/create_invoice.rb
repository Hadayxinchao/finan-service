module Soap
  module Operations
    # Creates a new invoice and returns its ID.
    #
    # Required params: customer_name, amount
    # Optional params: description
    class CreateInvoice
      def initialize(params)
        @params = params
      end

      def call
        invoice = Invoice.create!(
          customer_name: @params["customer_name"].presence || raise(ArgumentError, "customer_name is required"),
          amount:        parse_amount(@params["amount"]),
          description:   @params["description"]
        )

        { invoice_id: invoice.id }
      end

      private

      def parse_amount(value)
        raise ArgumentError, "amount is required" if value.blank?

        parsed = BigDecimal(value.to_s)
        raise ArgumentError, "amount must be positive" unless parsed > 0

        parsed
      rescue ArgumentError => e
        raise
      rescue => e
        raise ArgumentError, "invalid amount: #{value}"
      end
    end
  end
end
