module Soap
  # Parses a SOAP 1.1 envelope and extracts the operation name and its parameters.
  #
  # Usage:
  #   parsed = Soap::EnvelopeParser.new(request.body.read).parse
  #   parsed[:operation] #=> "CreateInvoice"
  #   parsed[:params]    #=> { "customer_name" => "Acme", "amount" => "1500.00", ... }
  class EnvelopeParser
    SOAP_NS = "http://schemas.xmlsoap.org/soap/envelope/".freeze

    def initialize(xml_body)
      @xml_body = xml_body
    end

    def parse
      doc  = Nokogiri::XML(@xml_body) { |cfg| cfg.strict }
      body = doc.at_xpath("//soap:Body", soap: SOAP_NS) ||
             doc.at_xpath("//*[local-name()='Body']")

      raise ArgumentError, "Missing SOAP Body" unless body

      # First child element of Body is the operation node
      operation_node = body.element_children.first
      raise ArgumentError, "No operation element in SOAP Body" unless operation_node

      operation = operation_node.name  # local name, no namespace prefix
      params    = extract_params(operation_node)

      { operation: operation, params: params }
    end

    private

    # Build a flat hash of param_name => text_content from direct children
    def extract_params(node)
      node.element_children.each_with_object({}) do |child, hash|
        hash[child.name] = child.text.strip
      end
    end
  end
end
