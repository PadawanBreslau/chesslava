class AccountBlueprint < Blueprinter::Base
  identifier :id

  fields :email

  association :lists, blueprint: PositionListBlueprint do |account, _options|
    account.position_lists.visible.order(:created_at)
  end
end
