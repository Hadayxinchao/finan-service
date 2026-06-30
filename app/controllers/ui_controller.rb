# Serves the browser-based SOAP test UI.
# Inherits ActionController::Base (not API) to get template rendering.
class UiController < ActionController::Base
  layout false

  # GET /ui
  def index; end
end
