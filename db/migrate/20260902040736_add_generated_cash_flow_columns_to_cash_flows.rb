class AddGeneratedCashFlowColumnsToCashFlows < ActiveRecord::Migration[7.0]
  def change
    {
      net_cash_generated_from_operating_activities: :decimal,
      net_cash_used_in_investing_activities: :decimal,
      net_cash_generated_from_financial_activities: :decimal
    }.each do |col, type|
      add_column :cash_flows, col, type unless column_exists?(:cash_flows, col)
    end
  end
end
