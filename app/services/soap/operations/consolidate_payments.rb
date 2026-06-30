module Soap
  module Operations
    # Sums all paid invoices within a date range.
    #
    # Required params: from_date (YYYY-MM-DD), to_date (YYYY-MM-DD)
    class ConsolidatePayments
      def initialize(params)
        @params = params
      end

      def call
        from = parse_date(@params["from_date"], "from_date")
        to   = parse_date(@params["to_date"],   "to_date")

        raise ArgumentError, "from_date must be before or equal to to_date" if from > to

        invoices = Invoice.paid_between(from.beginning_of_day, to.end_of_day)

        {
          total_amount:  invoices.sum(:amount).to_s,
          invoice_count: invoices.count.to_s,
          from_date:     from.to_s,
          to_date:       to.to_s
        }
      end

      private

      def parse_date(value, field_name)
        raise ArgumentError, "#{field_name} is required" if value.blank?
        Date.parse(value.to_s)
      rescue Date::Error
        raise ArgumentError, "#{field_name} must be YYYY-MM-DD format, got: #{value}"
      end
    end
  end
end
