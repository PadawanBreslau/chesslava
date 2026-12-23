require "base64"
require "open3"

class WorksheetBranding
  def initialize(account)
    @account = account
  end

  def preview
    { details: details, hasLogo: @account.logo.attached?, footer: footer }
  end

  def creator
    { details: details, logo: logo_png }
  end

  def footer
    @account.printable_footer_note.to_s.squish.presence
  end

  private

  def details
    [ @account.creator_name, @account.creator_role, @account.creator_club, @account.creator_contact ].filter_map do |value|
      value.to_s.squish.presence
    end
  end

  def logo_png
    logo = @account.logo
    return unless logo.attached? && logo.byte_size <= 2.megabytes

    data = logo.download
    type = Marcel::MimeType.for(StringIO.new(data))
    return unless Account::LOGO_TYPES.include?(type)

    render_png(type == "image/svg+xml" ? data : wrapped_raster(data, type))
  rescue ActiveStorage::FileNotFoundError, Errno::ENOENT
    nil
  end

  def wrapped_raster(data, type)
    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="300" height="300">
        <image width="300" height="300" href="data:#{type};base64,#{Base64.strict_encode64(data)}"/>
      </svg>
    SVG
  end

  def render_png(svg)
    # No input filename/base URI; restrict the subprocess that decodes uploaded images.
    png, _, status = Open3.capture3([ "rsvg-convert", "rsvg-convert" ], "--keep-aspect-ratio", "--width=300", "--height=300",
                                   stdin_data: svg, binmode: true, rlimit_cpu: 3, rlimit_as: 256.megabytes)
    png if status.success? && png.start_with?("\x89PNG\r\n\x1A\n".b)
  end
end
