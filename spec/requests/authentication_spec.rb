require "rails_helper"

RSpec.describe "Authentication", type: :request do
  let(:email) { "player@example.test" }
  let(:password) { "example passphrase" }
  let(:admin_password) { "different example passphrase" }

  it "allows account self-registration without creating an administrator" do
    expect {
      post account_registration_path, params: { account: { email: email, password: password, password_confirmation: password } }
    }.to change(Account, :count).by(1).and change(Administrator, :count).by(0)

    expect(response).to have_http_status(:redirect)
    expect(Account.find_by!(email: email)).to be_valid_password(password)
    expect(get("/administrators/sign_up")).to eq(404)
  end

  it "keeps account and administrator credentials and sessions separate" do
    Account.create!(email: email, password: password)
    administrator = Administrator.create!(email: email, password: admin_password)
    expect(administrator.reload.encrypted_password).not_to eq(admin_password)

    post administrator_session_path, params: { administrator: { email: email, password: password } }, as: :json
    expect(response).to have_http_status(:unauthorized)

    post account_session_path, params: { account: { email: email, password: password } }
    expect(response).to have_http_status(:redirect)
    post administrator_session_path, params: { administrator: { email: email, password: admin_password } }
    expect(response).to have_http_status(:redirect)

    delete destroy_account_session_path
    expect(request.session["warden.user.account.key"]).to be_nil
    expect(request.session["warden.user.administrator.key"]).to be_present
  end

  { account: Account, administrator: Administrator }.each do |scope, model|
    it "locks #{scope} on the third failed attempt and rejects the correct password while locked" do
      user = model.create!(email: email, password: password)
      session_path = public_send(:"#{scope}_session_path")

      3.times do |index|
        post session_path, params: { scope => { email: email, password: "incorrect" } }, as: :json
        expect(response).to have_http_status(:unauthorized)
        expect(user.reload.access_locked?).to eq(index == 2)
      end

      post session_path, params: { scope => { email: email, password: password } }, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
