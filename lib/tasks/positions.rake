namespace :positions do
  non_negative_integer = lambda do |value, name|
    next if value.nil?

    number = Integer(value, 10, exception: false)
    abort "#{name} must be a non-negative integer" unless number && number >= 0
    number
  end

  desc "Queue the asynchronous Lichess puzzle import (optional STEPS and OFFSET)"
  task download: :environment do
    steps = non_negative_integer.call(ENV["STEPS"] || ENV["STEP"], "STEPS")
    offset = non_negative_integer.call(ENV["OFFSET"], "OFFSET") || 0
    DownloadPositionsJob.perform_in(rand(5).minutes, offset, steps) unless steps == 0
  end
end
