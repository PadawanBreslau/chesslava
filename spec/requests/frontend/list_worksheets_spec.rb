require "rails_helper"
require "open3"

RSpec.describe "Printable list worksheets", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:account) { create(:account) }
  let(:list) { create(:position_list, name: "Rook tactics", account: account) }
  let(:position) { create(:position, solution: "1. e4 e5 2. Nf3") }

  def pdf_text
    text, error, status = Open3.capture3("pdftotext", "-layout", "-", "-", stdin_data: response.body, binmode: true)
    expect(status.success?).to be(true), error
    text.force_encoding(Encoding::UTF_8)
  end

  it "requires authentication for preview and downloads" do
    %i[json pdf jpg].each do |format|
      get list_worksheet_path(list, format: format)
      expect(response).to have_http_status(:unauthorized)
    end
  end

  context "when signed in" do
    before { sign_in account }

    it "does not expose foreign or archived lists in any format" do
      foreign = create(:position_list)
      archived = create(:position_list, account: account, visible: false)
      get list_path(list)
      expect(response).to have_http_status(:ok)

      [ foreign, archived ].product(%i[json pdf jpg]).each do |unavailable, format|
        get list_worksheet_path(unavailable, format: format)
        expect(response).to have_http_status(:not_found)
      end
    end

    it "previews the complete list in ordinal order, with only diagram fields" do
      positions = create_list(:position, 25)
      list.positions << positions.reverse
      create(:position)

      get list_worksheet_path(list.slug, format: :json), params: { page: 2 }

      expect(response).to have_http_status(:ok)
      expect(response.headers["Cache-Control"]).to include("no-store")
      expect(response.parsed_body).to eq(positions.map { |record| record.as_json(only: %i[id fen solution]) })
    end

    it "downloads an A4 PDF with the default worksheet fields and without solutions" do
      list.positions << position

      get list_worksheet_path(list, format: :pdf)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/pdf")
      expect(response.headers["Content-Disposition"]).to include("attachment", "#{list.slug}.pdf")
      expect(response.headers["Cache-Control"]).to include("no-store")
      text = pdf_text
      expect(text).to include("Rook tactics", "Name:", "Date:", "1. White to move", "Move:", "♜", "♔")
      expect(text).not_to include("Answer key", position.solution)
    end

    it "applies layout options and keeps diagram numbering and the answer key across pages" do
      list.positions << [ position, create(:position, fen: position.fen.sub(" w ", " b ")) ]

      get list_worksheet_path(list, format: :pdf), params: {
        columns: 1, student_header: false, writing_lines: false, coordinates: true, answer_key: true
      }

      first, second, answers = pdf_text.split("\f")
      expect(first).to include("1. White to move")
      expect(first).not_to include("Name:", "Move:", "2. Black to move")
      expect(first).to match(/a\s+b\s+c\s+d\s+e\s+f\s+g\s+h/)
      expect(second).to include("2. Black to move", "2/3")
      expect(second).not_to include("Answer key", position.solution)
      expect(answers).to include("Answer key", "1. #{position.solution}", "2. No solution available", "3/3")
    end

    it "includes the signed-in account's creator fields, logo, and repeated footer only when selected" do
      account.update!(creator_name: "Coach Example", creator_club: "Chess Club", creator_role: "Instructor",
                      creator_contact: "Club office", printable_footer_note: "Write down your move.")
      svg = '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>'
      account.logo.attach(io: StringIO.new(svg), filename: "logo.svg", content_type: "image/svg+xml")
      list.positions << position

      get list_worksheet_path(list, format: :pdf)
      expect(pdf_text).not_to include("Coach Example", "Write down your move.")
      expect(response.body.b).not_to include("/Subtype /Image")

      get list_worksheet_path(list, format: :pdf), params: { creator: true, footer: true, answer_key: true }
      first, answers = pdf_text.split("\f")
      expect(first).to include("Coach Example", "Chess Club", "Instructor", "Club office", "Write down your move.", "1/2")
      expect(first).to match(/Coach Example.*Instructor.*Chess Club.*Club office/)
      expect(answers).to include("Answer key", "Write down your move.", "2/2")
      expect(answers).not_to include("Coach Example")
      expect(response.body.b).to include("/Subtype /Image")
    end

    it "prints localized labels and Unicode list names" do
      account.update!(preferred_language: "pl")
      list.update!(name: "Łamigłówki")
      list.positions << position

      get list_worksheet_path(list, format: :pdf)

      expect(pdf_text).to include("Łamigłówki", "Imię:", "Ruch białych")
    end

    it "uses the account language for the answer sheet" do
      account.update!(preferred_language: "pl")
      list.positions << create(:position)

      get list_worksheet_path(list, format: :pdf), params: { answer_key: true }

      expect(pdf_text).to include("Klucz odpowiedzi", "Brak rozwiązania")
    end

    it "downloads a JPEG image for a single page" do
      list.positions << position

      get list_worksheet_path(list, format: :jpg)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("image/jpeg")
      expect(response.headers["Content-Disposition"]).to include("attachment", "#{list.slug}.jpg")
      expect(response.body.b).to start_with("\xFF\xD8\xFF".b)
    end

    it "downloads a ZIP containing every JPEG page for a multi-page sheet" do
      list.positions << [ position, create(:position) ]

      get list_worksheet_path(list, format: :jpg), params: { columns: 1 }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/zip")
      expect(response.headers["Content-Disposition"]).to include("attachment", "#{list.slug}.zip")
      Zip::File.open_buffer(response.body.b) do |zip|
        expect(zip.entries.map(&:name)).to eq(%w[page-1.jpg page-2.jpg])
        expect(zip.entries).to all(satisfy { |entry| entry.get_input_stream.read(3) == "\xFF\xD8\xFF".b })
      end
    end
  end
end
