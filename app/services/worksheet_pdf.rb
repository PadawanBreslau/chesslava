class WorksheetPdf
  FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
  CATALOG = Rails.root.join("app/frontend/locales")
  LABELS = JSON.parse(CATALOG.join("positions.json").read).merge(JSON.parse(CATALOG.join("worksheet.json").read)).freeze
  GAP = 14
  DIAGRAM_HEADING_HEIGHT = 18

  def initialize(title:, positions:, options:, creator: nil, footer: nil, locale: StudioLocale::DEFAULT)
    @title, @positions, @options = title, positions, options
    @creator, @footer = creator, footer
    @locale = StudioLocale.resolve(locale)
    @pdf = Prawn::Document.new(page_size: "A4", bottom_margin: footer ? 140 : 62)
    @pdf.font(ENV.fetch("WORKSHEET_FONT", FONT))
    @columns = @options.fetch(:columns)
    @cell_width = [ (@pdf.bounds.width - GAP * (@columns - 1)) / @columns, 440 ].min
  end

  def render
    draw_header
    @positions.each_slice(@columns).with_index { |positions, row| draw_row(positions, row) }
    draw_answer_key if @options[:answer_key] && @positions.any?
    draw_footer
    @pdf.render
  end

  private

  def label(key)
    labels = LABELS.fetch(key)
    return StudioLocale::GREEK.fetch("messages").fetch(key) if @locale == "el"

    labels.fetch(@locale) { labels.fetch("en") }
  end

  def draw_header
    draw_creator if @creator
    @pdf.text @title, size: 20
    if @options[:student_header]
      @pdf.move_down 6
      draw_student_header
    end
    @pdf.move_down GAP
  end

  def draw_creator
    logo = @creator[:logo]
    details = @creator[:details].join(" · ")
    @pdf.image StringIO.new(logo), fit: [ 42, 42 ] if logo
    @pdf.text_box details, at: [ logo ? 54 : 0, @pdf.cursor ], width: @pdf.bounds.width - (logo ? 54 : 0),
                  height: 42, valign: :center, size: 10, overflow: :shrink_to_fit if details.present?
    @pdf.move_down 48 if logo || details.present?
  end

  def draw_student_header
    width = @pdf.bounds.width
    top = @pdf.cursor
    { worksheetName: [ 0, width - 122 ], worksheetDate: [ width - 104, width ] }.each do |key, (left, right)|
      text = "#{label(key.to_s)}:"
      @pdf.text_box text, at: [ left, top ], width: right - left, height: 15, size: 10
      @pdf.stroke_horizontal_line left + @pdf.width_of(text, size: 10) + 6, right, at: top - 12
    end
    @pdf.move_down 16
  end

  def draw_row(positions, row)
    @pdf.start_new_page if @pdf.cursor < row_height
    top = @pdf.cursor
    inset = @columns == 1 ? (@pdf.bounds.width - @cell_width) / 2 : 0
    positions.each_with_index do |position, column|
      draw_diagram(position.fen, row * @columns + column + 1, inset + column * (@cell_width + GAP), top)
    end
    @pdf.move_down row_height
  end

  def draw_diagram(fen, number, x, top)
    turn = label(fen.split[1] == "b" ? "positionBlackToMove" : "positionWhiteToMove")
    @pdf.text_box "#{number}. #{turn}", at: [ x, top ], width: @cell_width, height: DIAGRAM_HEADING_HEIGHT,
                  size: 10, single_line: true, overflow: :shrink_to_fit
    board_top = top - DIAGRAM_HEADING_HEIGHT
    board.draw(fen, x, board_top)
    draw_move_line(x, board_top - board.height) if @options[:writing_lines]
  end

  def board
    @board ||= Board.new(@pdf, @cell_width, coordinates: @options[:coordinates])
  end

  def row_height
    DIAGRAM_HEADING_HEIGHT + board.height + (@options[:writing_lines] ? 18 : 0) + GAP
  end

  def draw_move_line(x, y)
    @pdf.text_box "#{label('worksheetMove')}:", at: [ x, y - 3 ], width: @cell_width, height: 13, size: 9
    @pdf.stroke_horizontal_line x, x + @cell_width, at: y - 16
  end

  def draw_answer_key
    @pdf.start_new_page
    @pdf.text label("worksheetAnswerKey"), size: 12
    @positions.each_with_index do |position, index|
      @pdf.text "#{index + 1}. #{position.solution.presence || label('worksheetNoSolution')}", size: 9
    end
  end

  def draw_footer
    width = @pdf.bounds.width
    note_height = @footer ? 78 : 0
    @pdf.repeat(:all) do
      @pdf.stroke_horizontal_line 0, width, at: -8
      @pdf.text_box @footer, at: [ 0, -14 ], width: width, height: note_height, size: 9, overflow: :shrink_to_fit if @footer
    end
    @pdf.number_pages "<page>/<total>", at: [ 0, -14 - note_height ], width: width, align: :right, size: 9
  end
end
