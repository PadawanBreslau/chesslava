require "chess"

class PositionAnalysis
  class InvalidPosition < StandardError; end
  class Unavailable < StandardError; end
  class Busy < StandardError; end

  MOVE = /\A[a-h][1-8][a-h][1-8][qrbn]?\z/
  SEARCH_SLOT = Mutex.new

  def self.engines
    Rails.root.glob("engine/*").select do |path|
      path.basename.to_s.match?(/\A[\w.-]+\z/) && !path.symlink? && path.file? && path.executable?
    end.index_by { |path| path.basename.to_s }
  end

  def self.call(engine_path, fen, moves, &)
    position = new(fen, moves).uci_position
    raise Busy unless SEARCH_SLOT.try_lock

    begin
      search(engine_path, position, &)
    ensure
      SEARCH_SLOT.unlock
    end
  end

  def self.search(path, position, &)
    engine = Engine.new(engine_path: path.to_s, response_timeout: 2, reconnections: 0)
    Timeout.timeout(5) { engine.lines(position, &) }
  rescue PhilioUCI::InvalidEngineOptionException, PhilioUCI::InvalidEngineCallException, SystemCallError, IOError, Timeout::Error
    raise Unavailable
  ensure
    engine&.close
  end
  private_class_method :search

  def initialize(fen, moves)
    raise InvalidPosition unless moves.is_a?(String) && moves.bytesize <= 1536

    @fen = fen
    @moves = moves.split
    raise InvalidPosition unless @moves.size <= 256 && @moves.all? { |move| MOVE.match?(move) }
  end

  def uci_position
    raise InvalidPosition unless valid_fen?

    game = Chess::Game.new
    game.set_fen!(@fen)
    game.moves = @moves
    @moves.empty? ? @fen : "#{@fen} moves #{@moves.join(' ')}"
  rescue Chess::BadNotationError, Chess::IllegalMoveError, Chess::InvalidFenFormatError
    raise InvalidPosition
  end

  private

  def valid_fen?
    return false unless @fen.bytesize <= 100 && FenValidator.valid?(@fen)

    board, _, _, _, halfmove, fullmove = @fen.split
    board.count("K") == 1 && board.count("k") == 1 && halfmove.to_i < 1_000_000 && fullmove.to_i < 1_000_000
  end

  class Engine < PhilioUCI::Engine
    def establish_connection_with_engine
      output, input, @process = super
      [ output, input ]
    end

    def lines(position, &)
      configure
      send_command("position", "fen", position)
      output = send_command("go", "movetime", 500)
      output += engine_response(until_token: "bestmove") unless best_move(output)
      variations(output, &)
    end

    def close
      send_command("quit")
    ensure
      reap_process
    end

    private

    def reap_process
      return if @process.join(0.25)

      Process.kill("KILL", @process.pid)
      @process.join
    rescue Errno::ESRCH
      @process.join
    end

    def configure
      options = send_command("uci")
      multipv = options.filter_map { |line| line[/\Aoption name MultiPV type spin .* max (\d+)/, 1] }.first
      send_engine_option("MultiPV", [ 3, multipv.to_i ].min) if multipv.to_i.positive?
      send_command("isready")
    end

    def best_move(output)
      output.find { |line| line.start_with?("bestmove ") }&.split&.fetch(1, nil)
    end

    def variations(output)
      lines = parsed_variations(output)
      yield lines.map { |data| data.slice(:score, :mate, :score_bound, :depth) } if block_given?
      lines.map { |data| data.fetch(:variation) }
    end

    def parsed_variations(output)
      lines = PhilioUCI::DataParser.parse_eval_strings(output).sort_by { |rank, _| rank.to_i }.first(3).map(&:last)
      return lines if lines.any?

      move = best_move(output)
      move && MOVE.match?(move) ? [ { variation: move } ] : []
    end
  end
  private_constant :Engine
end
