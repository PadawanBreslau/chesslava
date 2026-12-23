class WorksheetPdf
  class Board
    PIECES = "KQRBNPkqrbnp".chars.zip("♔♕♖♗♘♙♚♛♜♝♞♟".chars).to_h.freeze
    GUTTER = 12

    def initialize(pdf, width, coordinates:)
      @pdf = pdf
      @gutter = coordinates ? GUTTER : 0
      @size = width - @gutter
      @square = @size / 8
    end

    def height
      @size + @gutter
    end

    def draw(fen, x, y)
      board_x = x + @gutter
      ranks(fen).each_with_index do |rank, row|
        rank.each_with_index { |piece, column| draw_square(piece, board_x, y, row, column) }
      end
      @pdf.stroke_rectangle [ board_x, y ], @size, @size
      draw_coordinates(x, y) if @gutter.positive?
    end

    private

    def ranks(fen)
      fen.split.first.split("/").map { |rank| rank.gsub(/[1-8]/) { |digit| " " * digit.to_i }.chars }
    end

    def draw_square(piece, x, y, row, column)
      point = [ x + column * @square, y - row * @square ]
      @pdf.fill_color((row + column).even? ? "F7F7F5" : "BDBDB9")
      @pdf.fill_rectangle point, @square, @square
      @pdf.fill_color "151515"
      return unless PIECES.key?(piece)

      centered_text(PIECES.fetch(piece), point, width: @square, height: @square, size: @square * 0.94)
    end

    def draw_coordinates(x, y)
      8.times do |index|
        centered_text((8 - index).to_s, [ x, y - index * @square ], width: @gutter, height: @square, size: 8)
        centered_text(("a".ord + index).chr, [ x + @gutter + index * @square, y - @size ],
                      width: @square, height: @gutter, size: 8)
      end
    end

    def centered_text(text, point, **options)
      @pdf.text_box text, at: point, align: :center, valign: :center, overflow: :shrink_to_fit, **options
    end
  end
end
