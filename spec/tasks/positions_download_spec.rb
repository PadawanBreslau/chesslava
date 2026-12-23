require "rails_helper"
require "rake"

RSpec.describe "positions:download" do
  let(:rake) { Rake::Application.new }

  around do |example|
    Rake.with_application(rake) do
      rake.define_task(Rake::Task, :environment)
      load Rails.root.join("lib/tasks/positions.rake")
      example.run
    end
  end

  before do
    allow(DownloadPositionsJob).to receive(:perform_in)
    allow(ENV).to receive(:[]).and_call_original
    %w[STEPS STEP OFFSET].each { |name| allow(ENV).to receive(:[]).with(name).and_return(nil) }
  end

  it "schedules an unlimited import from the first row by default" do
    rake["positions:download"].invoke

    expect(DownloadPositionsJob).to have_received(:perform_in).with(satisfy { |wait| wait.between?(0, 4.minutes) }, 0, nil)
  end

  it "accepts a step limit and an offset" do
    allow(ENV).to receive(:[]).with("STEPS").and_return("2")
    allow(ENV).to receive(:[]).with("OFFSET").and_return("100")

    rake["positions:download"].invoke

    expect(DownloadPositionsJob).to have_received(:perform_in).with(satisfy { |wait| wait.between?(0, 4.minutes) }, 100, 2)
  end

  it "schedules no jobs with STEP=0" do
    allow(ENV).to receive(:[]).with("STEP").and_return("0")

    rake["positions:download"].invoke

    expect(DownloadPositionsJob).not_to have_received(:perform_in)
  end
end
