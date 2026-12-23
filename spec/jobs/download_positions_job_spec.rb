require "rails_helper"

RSpec.describe DownloadPositionsJob do
  let(:rows) { [] }
  let(:total) { 0 }
  let(:http) { instance_double(Net::HTTP) }
  let(:response) do
    instance_double(Net::HTTPOK, value: nil, body: { rows: rows, num_rows_total: total }.to_json)
  end

  before do
    allow(Net::HTTP).to receive(:start).and_yield(http)
    allow(http).to receive(:get).and_return(response)
    allow(described_class).to receive(:perform_in)
  end

  it "requests the Lichess dataset at the given offset using HTTPS" do
    described_class.new.perform(100)

    expect(Net::HTTP).to have_received(:start).with("datasets-server.huggingface.co", 443,
                                                   use_ssl: true, open_timeout: 5, read_timeout: 30, max_retries: 0)
    expect(http).to have_received(:get).with(
      "/rows?dataset=Lichess%2Fchess-puzzles&config=default&split=train&offset=100&length=100"
    )
    expect(described_class).not_to have_received(:perform_in)
  end

  context "with a nonempty page" do
    let(:rows) { [ { row: { Popularity: -1 } } ] }
    let(:total) { 105 }

    it "advances by the number of source rows even if none were imported" do
      described_class.new.perform(100, 2)

      expect(described_class).to have_received(:perform_in).with(satisfy { |wait| wait.between?(0, 4.minutes) }, 101, 1)
    end

    it "keeps an unlimited import unlimited" do
      described_class.new.perform(100)

      expect(described_class).to have_received(:perform_in).with(satisfy { |wait| wait.between?(0, 4.minutes) }, 101, nil)
    end

    it "does not enqueue a job after the last requested step or the last row" do
      described_class.new.perform(100, 1)
      described_class.new.perform(104)

      expect(described_class).not_to have_received(:perform_in)
    end
  end

  it "lets Sidekiq retry unsuccessful HTTP requests 10 times without advancing" do
    allow(response).to receive(:value).and_raise(Net::HTTPServerException.new("429", response))

    expect { described_class.new.perform }.to raise_error(Net::HTTPServerException)
    expect(described_class.get_sidekiq_options.fetch("retry")).to eq(10)
    expect(described_class).not_to have_received(:perform_in)
  end
end
