class PositionListFinder
  def self.call(scope, identifier)
    if identifier.to_s.match?(PositionFinder::UUID_FORMAT)
      scope.find(identifier)
    else
      scope.find_by!(slug: identifier.to_s)
    end
  end
end
