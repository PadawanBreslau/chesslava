module Frontend
  class ListsController < StudioController
    before_action :authenticate_account!
    before_action :find_list, only: %i[show update destroy]

    def index
      list = visible_lists.first
      return redirect_to list_path(list) if list

      render inertia: "lists/show", props: { list: nil }
    end

    def show
      pagination, records = position_page(@list.positions)
      props = position_props(records, pagination).merge(list: PositionListBlueprint.render_as_hash(@list))
      render inertia: "lists/show", props: props.merge(taxonomy_props, worksheetBranding: WorksheetBranding.new(current_account).preview)
    end

    def create
      list = visible_lists.build(list_params)
      return redirect_with_errors(list, lists_path) unless list.save

      redirect_to list_path(list), status: :see_other
    end

    def update
      return redirect_with_errors(@list, list_path(@list)) unless @list.update(list_params)

      redirect_to list_path(@list), status: :see_other
    end

    def destroy
      @list.archive!
      redirect_to lists_path, status: :see_other
    end

    private

    def find_list
      @list = PositionListFinder.call(visible_lists, params[:id])
    end

    def list_params
      params.permit(:name, :description)
    end

    def taxonomy_props
      ids = @list.positions.select(:id)
      { levels: level_names(ids), subcategories: subcategory_names(ids) }
    end

    def level_names(ids)
      levels = Level.joins(:positions).where(positions: { id: ids }).distinct.order(:ordinal_value, :name)
      levels.pluck(:name, :slug, :ordinal_value).map { |name, slug| StudioLocale.taxonomy_name("levels", slug, name) }.uniq
    end

    def subcategory_names(ids)
      subcategories = Subcategory.joins(:positions, :category).where(positions: { id: ids }).distinct.order(:name)
      subcategories.pluck(:name, :slug, "categories.slug").map do |name, slug, category_slug|
        StudioLocale.taxonomy_name("subcategories", "#{category_slug}/#{slug}", name)
      end.uniq
    end

    def redirect_with_errors(list, fallback)
      redirect_back_or_to fallback, allow_other_host: false, status: :see_other, inertia: { errors: list.errors }
    end
  end
end
