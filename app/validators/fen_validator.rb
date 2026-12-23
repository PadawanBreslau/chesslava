class FenValidator < ActiveModel::EachValidator
  FIELDS = %r{\A([prnbqkPRNBQK1-8/]+) [wb] (-|K?Q?k?q?) (-|[a-h][36]) [0-9]+ [1-9][0-9]*\z}

  def validate_each(record, attribute, value)
    return if value.blank? || self.class.valid?(value)

    record.errors.add(attribute, "must be a valid FEN")
  end

  def self.valid?(value)
    fields = FIELDS.match(value)
    fields && fields[2].present? && valid_board?(fields[1])
  end

  def self.valid_board?(board)
    ranks = board.split("/", -1)
    ranks.size == 8 && ranks.all? { |rank| valid_rank?(rank) }
  end

  def self.valid_rank?(rank)
    !rank.match?(/[1-8]{2}/) && rank.each_char.sum { |square| square.to_i.nonzero? || 1 } == 8
  end

  private_class_method :valid_board?, :valid_rank?
end
