class WorksheetPdf
  FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
  CATALOG = Rails.root.join("app/frontend/locales")
  LABELS = JSON.parse(CATALOG.join("positions.json").read).merge(JSON.parse(CATALOG.join("worksheet.json").read)).freeze
  GAP = 14
  DIAGRAM_HEADING_HEIGHT = 18

  def initialize(title:, positions:, options:)
    @title, @positions, @options = title, positions, options
    @pdf = Prawn::Document.new(page_size: "A4")
    @pdf.font(ENV.fetch("WORKSHEET_FONT", FONT))
    @columns = @options.fetch(:columns)
    @cell_width = (@pdf.bounds.width - GAP * (@columns - 1)) / @columns
  end

  def render
    draw_header
    @positions.each_slice(@columns).with_index { |positions, row| draw_row(positions, row) }
    draw_answer_key if @options[:answer_key] && @positions.any?
    @pdf.render
  end

  private

  def label(key)
    labels = LABELS.fetch(key)
    labels.fetch(I18n.locale.to_s) { labels.fetch("en") }
  end

  def draw_header
    @pdf.text @title, size: 20
    if @options[:student_header]
      @pdf.move_down 6
      @pdf.text "#{label('worksheetName')}: ______________________    #{label('worksheetDate')}: ____________", size: 10
    end
    @pdf.move_down GAP
  end

  def draw_row(positions, row)
    @pdf.start_new_page if @pdf.cursor < row_height
    top = @pdf.cursor
    positions.each_with_index do |position, column|
      draw_diagram(position.fen, row * @columns + column + 1, column * (@cell_width + GAP), top)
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
    @pdf.start_new_page if @pdf.cursor < 44
    @pdf.stroke_horizontal_rule
    @pdf.move_down 8
    @pdf.text label("worksheetAnswerKey"), size: 12
    @positions.each_with_index do |position, index|
      @pdf.text "#{index + 1}. #{position.solution.presence || label('worksheetNoSolution')}", size: 9
    end
  end
end
