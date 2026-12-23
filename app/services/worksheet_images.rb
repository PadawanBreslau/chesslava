require "open3"
require "tmpdir"

class WorksheetImages
  def self.call(pdf)
    Dir.mktmpdir("worksheet-") do |dir|
      pages = rasterize(pdf, dir)
      return [ "jpg", File.binread(pages.first) ] if pages.one?

      [ "zip", archive(pages) ]
    end
  end

  def self.rasterize(pdf, dir)
    _, _, status = Open3.capture3([ "pdftoppm", "pdftoppm" ], "-jpeg", "-scale-to-x", "2480", "-scale-to-y", "3508",
                                 "-", File.join(dir, "page"), stdin_data: pdf, binmode: true)
    pages = Dir.glob(File.join(dir, "page-*.jpg")).sort
    raise "Could not render worksheet images" unless status.success? && pages.any?

    pages
  end

  def self.archive(pages)
    Zip::OutputStream.write_buffer do |zip|
      pages.each do |page|
        zip.put_next_entry(File.basename(page))
        zip.write(File.binread(page))
      end
    end.string
  end

  private_class_method :rasterize, :archive
end
