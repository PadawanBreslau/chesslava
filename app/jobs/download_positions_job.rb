require "net/http"

class DownloadPositionsJob
  include Sidekiq::Job

  sidekiq_options queue: :position_imports, retry: 10

  ROWS_URL = "https://datasets-server.huggingface.co/rows".freeze
  PAGE_SIZE = 100

  def perform(offset = 0, steps = nil)
    return if steps == 0

    page = fetch_page(offset)
    rows = page.fetch("rows")
    LichessPositionImporter.new.call(rows)
    enqueue_next_page(offset, rows.size, page.fetch("num_rows_total"), steps)
  end

  private

  def fetch_page(offset)
    uri = URI(ROWS_URL)
    uri.query = URI.encode_www_form(dataset: "Lichess/chess-puzzles", config: "default",
                                    split: "train", offset: offset, length: PAGE_SIZE)
    response = request_page(uri)
    response.value
    JSON.parse(response.body)
  end

  def request_page(uri)
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 30, max_retries: 0) do |http|
      http.get(uri.request_uri)
    end
  end

  def enqueue_next_page(offset, count, total, steps)
    next_offset = offset + count
    return if count.zero? || next_offset >= total || steps == 1

    self.class.perform_in(rand(5).minutes, next_offset, steps && steps - 1)
  end
end
