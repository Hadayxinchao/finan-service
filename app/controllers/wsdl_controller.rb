# WsdlController renders an ERB-based XML template.
# Inherits from ActionController::Base (not API) to get ActionView support.
class WsdlController < ActionController::Base
  # GET /soap/wsdl
  def show
    render template: "wsdl/service", formats: [:xml], layout: false,
           content_type: "text/xml"
  end
end
