class PaginationBlueprint < Blueprinter::Base
  fields :page, :limit, :count, :pages, :previous, :next
end
