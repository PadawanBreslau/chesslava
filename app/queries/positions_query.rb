class PositionsQuery
  def self.call(relation: Position.all, **filters)
    new(relation: relation, **filters).call
  end

  def initialize(relation: Position.all, level: nil, category: nil, subcategory: nil)
    @relation = relation
    @level = level
    @category = category
    @subcategory = subcategory
  end

  def call
    scope = by_level(@relation)
    scope = by_category(scope)
    scope = by_subcategory(scope)
    scope.distinct
  end

  private

  def by_level(scope)
    return scope unless @level

    scope.joins(:levels).where(levels: { id: ids_for(@level) })
  end

  def by_category(scope)
    return scope unless @category

    scope.left_joins(:direct_categories, :subcategories)
         .where(categories: { id: ids_for(@category) })
         .or(scope.where(subcategories: { category_id: ids_for(@category) }))
  end

  def by_subcategory(scope)
    return scope unless @subcategory

    scope.joins(:subcategories).where(subcategories: { id: ids_for(@subcategory) })
  end

  def ids_for(value)
    Array(value).map { |item| item.respond_to?(:id) ? item.id : item }
  end
end
