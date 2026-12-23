require "rails_helper"

RSpec.describe "Public error pages", type: :request do
  let(:exceptions) { ActionDispatch::PublicExceptions.new(Rails.public_path) }
  let(:client) { Rack::MockRequest.new(exceptions) }

  it "serves the branded 404 with recovery links and preserves its status" do
    page = client.get("/404", "HTTP_ACCEPT" => "text/html")
    document = Nokogiri::HTML(page.body)

    expect(page.status).to eq(404)
    expect(document.at_css("h1").text).to eq("This page stepped off the board.")
    expect(document.css("nav a").map { |link| link["href"] }).to eq([ account_root_path, lists_path ])
  end

  it "serves the branded 500 with retry and sign-in actions and preserves its status" do
    page = client.get("/500", "HTTP_ACCEPT" => "text/html")
    document = Nokogiri::HTML(page.body)

    expect(page.status).to eq(500)
    expect(document.at_css("h1").text).to eq("Pieces got knocked over.")
    expect(document.css("nav a").map { |link| link["href"] }).to eq([ "", new_account_session_path ])
  end
end
