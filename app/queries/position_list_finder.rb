class PositionListFinder
  def self.call(scope, identifier)
    return scope.find_by!(slug: identifier.to_s) unless identifier.to_s.match?(PositionFinder::UUID_FORMAT)

    scope.find_by(slug: identifier.to_s) || scope.find(identifier)
  end
end
