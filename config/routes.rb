Rails.application.routes.draw do
  # SOAP service routes
  scope :soap do
    get  :wsdl,     to: "wsdl#show"
    post :endpoint, to: "soap#endpoint"
  end

  # Browser test UI
  get "ui" => "ui#index", as: :ui

  # Health check (used by load balancers / uptime monitors)
  get "up" => "rails/health#show", as: :rails_health_check
end
