class SoapController < ApplicationController
  # ActionController::API has no CSRF protection — no skip needed

  OPERATIONS = {
    "CreateInvoice"       => Soap::Operations::CreateInvoice,
    "CheckPaymentStatus"  => Soap::Operations::CheckPaymentStatus,
    "ConsolidatePayments" => Soap::Operations::ConsolidatePayments
  }.freeze

  # POST /soap/endpoint
  def endpoint
    body   = request.body.read
    parsed = Soap::EnvelopeParser.new(body).parse
    result = invoke_operation(parsed[:operation], parsed[:params])

    render xml: Soap::ResponseBuilder.success(parsed[:operation], result)
  rescue ArgumentError => e
    render xml: Soap::ResponseBuilder.fault(e.message, code: "Client"),
           status: :bad_request
  rescue ActiveRecord::RecordInvalid => e
    render xml: Soap::ResponseBuilder.fault(e.message, code: "Client"),
           status: :unprocessable_entity
  rescue => e
    Rails.logger.error "[SoapController] #{e.class}: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
    render xml: Soap::ResponseBuilder.fault("Internal server error"),
           status: :internal_server_error
  end

  private

  def invoke_operation(operation, params)
    klass = OPERATIONS[operation]
    raise ArgumentError, "Unknown operation: #{operation}" unless klass

    klass.new(params).call
  end
end
