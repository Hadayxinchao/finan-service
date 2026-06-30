module Soap
  # Builds SOAP 1.1 response envelopes.
  #
  # Usage:
  #   Soap::ResponseBuilder.success("CreateInvoice", { invoice_id: 42 })
  #   Soap::ResponseBuilder.fault("Unknown operation: Foo")
  module ResponseBuilder
    SOAP_NS  = "http://schemas.xmlsoap.org/soap/envelope/".freeze
    FIN_NS   = "urn:FinancialService".freeze

    # Returns a SOAP success envelope as a String.
    # result_hash keys become child elements of the response wrapper.
    def self.success(operation, result_hash)
      builder = Nokogiri::XML::Builder.new(encoding: "UTF-8") do |xml|
        xml["soapenv"].Envelope(
          "xmlns:soapenv" => SOAP_NS,
          "xmlns:fin"     => FIN_NS
        ) do
          xml["soapenv"].Body do
            xml["fin"].send(:"#{operation}Response") do
              result_hash.each do |key, value|
                xml.send(key.to_s, value.to_s)
              end
            end
          end
        end
      end

      builder.to_xml
    end

    # Returns a standard SOAP Fault envelope as a String.
    def self.fault(message, code: "Server")
      builder = Nokogiri::XML::Builder.new(encoding: "UTF-8") do |xml|
        xml["soapenv"].Envelope("xmlns:soapenv" => SOAP_NS) do
          xml["soapenv"].Body do
            xml["soapenv"].Fault do
              xml.faultcode "soapenv:#{code}"
              xml.faultstring message.to_s
            end
          end
        end
      end

      builder.to_xml
    end
  end
end
