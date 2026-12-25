class PositionFinder
  UUID_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
  NUMBER_FORMAT = /\A-?\d+\z/

  def self.call(identifier)
    case identifier.to_s
    when UUID_FORMAT then Position.find(identifier)
    when NUMBER_FORMAT then Position.find_by!(ordinal_number: identifier)
    else raise ActiveRecord::RecordNotFound
    end
  end
end
