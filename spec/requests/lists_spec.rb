require "rails_helper"

RSpec.describe "Position lists and account endpoints", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:other_account) { create(:account) }
  let(:json) { response.parsed_body }

  describe "authentication" do
    it "rejects anonymous requests with 401" do
      list = create(:position_list, account: account)

      [ [ :get, "/api/v1/lists" ], [ :get, "/api/v1/lists/#{list.id}" ], [ :post, "/api/v1/lists" ],
        [ :put, "/api/v1/lists/#{list.id}" ], [ :put, "/api/v1/lists/#{list.id}/archive" ],
        [ :get, "/api/v1/me" ] ].each do |verb, path|
        public_send(verb, path)
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  context "when signed in" do
    before { sign_in account }

    describe "GET /api/v1/lists" do
      it "returns only own visible lists" do
        mine = create(:position_list, account: account, description: "Mine")
        create(:position_list, account: account, visible: false)
        create(:position_list, account: other_account)

        get "/api/v1/lists"

        expect(response).to have_http_status(:ok)
        expect(json).to contain_exactly(include("id" => mine.id, "name" => mine.name, "slug" => mine.slug,
                                                "description" => "Mine", "visible" => true))
      end
    end

    describe "GET /api/v1/lists/:id" do
      let!(:list) { create(:position_list, account: account, name: "Endgames") }

      it "finds a list by uuid or slug" do
        [ list.id, list.slug ].each do |identifier|
          get "/api/v1/lists/#{identifier}"

          expect(response).to have_http_status(:ok)
          expect(json["id"]).to eq(list.id)
        end
      end

      it "returns 404 for unknown, archived or foreign lists" do
        archived = create(:position_list, account: account).tap(&:archive!)
        foreign = create(:position_list, account: other_account)

        [ "unknown", SecureRandom.uuid, archived.slug, foreign.id, foreign.slug ].each do |identifier|
          get "/api/v1/lists/#{identifier}"
          expect(response).to have_http_status(:not_found)
        end
      end
    end

    describe "POST /api/v1/lists" do
      it "creates a list for the current account" do
        expect { post "/api/v1/lists", params: { name: "Openings", description: "Study" }, as: :json }
          .to change { account.position_lists.count }.by(1)

        expect(response).to have_http_status(:created)
        expect(json).to include("name" => "Openings", "description" => "Study", "visible" => true)
        expect(json["slug"]).to be_present
      end

      it "returns validation errors" do
        post "/api/v1/lists", params: { name: "" }, as: :json

        expect(response).to have_http_status(:unprocessable_content)
        expect(json["errors"]).to be_present
      end

      it "allows an unlimited number of lists" do
        create_list(:position_list, 12, account: account)

        post "/api/v1/lists", params: { name: "One more" }, as: :json

        expect(response).to have_http_status(:created)
      end
    end

    describe "PUT /api/v1/lists/:id" do
      let!(:list) { create(:position_list, account: account) }

      it "updates the list" do
        put "/api/v1/lists/#{list.id}", params: { description: "Updated" }, as: :json

        expect(response).to have_http_status(:ok)
        expect(list.reload.description).to eq("Updated")
      end

      it "returns validation errors" do
        put "/api/v1/lists/#{list.slug}", params: { name: "" }, as: :json

        expect(response).to have_http_status(:unprocessable_content)
      end

      it "does not update foreign lists" do
        foreign = create(:position_list, account: other_account, description: "Original")

        put "/api/v1/lists/#{foreign.id}", params: { description: "Hacked" }, as: :json

        expect(response).to have_http_status(:not_found)
        expect(foreign.reload.description).to eq("Original")
      end
    end

    describe "PUT /api/v1/lists/:id/archive" do
      it "marks the list as not visible" do
        list = create(:position_list, account: account)

        put "/api/v1/lists/#{list.slug}/archive"

        expect(response).to have_http_status(:ok)
        expect(json["visible"]).to be(false)
        expect(list.reload).not_to be_visible
      end

      it "does not archive foreign lists" do
        foreign = create(:position_list, account: other_account)

        put "/api/v1/lists/#{foreign.id}/archive"

        expect(response).to have_http_status(:not_found)
        expect(foreign.reload).to be_visible
      end
    end

    describe "GET /api/v1/me" do
      it "returns account data with visible lists" do
        list = create(:position_list, account: account)
        create(:position_list, account: account, visible: false)
        create(:position_list, account: other_account)

        get "/api/v1/me"

        expect(response).to have_http_status(:ok)
        expect(json).to include("id" => account.id, "email" => account.email)
        expect(json).not_to include("encrypted_password")
        expect(json["lists"].pluck("id")).to eq([ list.id ])
      end
    end
  end
end
