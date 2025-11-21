class DocsController < ActionController::Base
  def index
  end

  def openapi
    send_file Rails.root.join("docs", "openapi.yaml"),
              type: "application/x-yaml",
              disposition: "inline"
  end
end
