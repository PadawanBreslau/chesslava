namespace :positions do
  desc "Queue the asynchronous Lichess puzzle import (optional STEPS and OFFSET)"
  task download: :environment do
    steps = position_download_integer(ENV["STEPS"] || ENV["STEP"], "STEPS")
    offset = position_download_integer(ENV["OFFSET"], "OFFSET") || 0
    DownloadPositionsJob.perform_async(offset, steps) unless steps == 0
  end

  def position_download_integer(value, name)
    return if value.nil?

    number = Integer(value, 10, exception: false)
    abort "#{name} must be a non-negative integer" unless number && number >= 0
    number
  end
end
