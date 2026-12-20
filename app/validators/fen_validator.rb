class FenValidator < ActiveModel::EachValidator
  FIELDS = %r{\A([prnbqkPRNBQK1-8/]+) [wb] (-|K?Q?k?q?) (-|[a-h][36]) [0-9]+ [1-9][0-9]*\z}

  def validate_each(record, attribute, value)
    return if value.blank?

    fields = FIELDS.match(value)
    return if fields && fields[2].present? && valid_board?(fields[1])

    record.errors.add(attribute, "must be a valid FEN")
  end

  private

  def valid_board?(board)
    ranks = board.split("/", -1)
    ranks.size == 8 && ranks.all? { |rank| valid_rank?(rank) }
  end

  def valid_rank?(rank)
    !rank.match?(/[1-8]{2}/) && rank.each_char.sum { |square| square.to_i.nonzero? || 1 } == 8
  end
end
