class AddFinancialStatementFieldsToTables < ActiveRecord::Migration[7.0]
  def change
    # Companies
    add_column :companies, :advocates, :string unless column_exists?(:companies, :advocates)
    add_column :companies, :registered_office, :string unless column_exists?(:companies, :registered_office)

    # Balance Sheets
    {
      share_capital: :decimal,
      retained_earnings: :decimal,
      shareholder_funds: :decimal,
      borrowings: :decimal,
      property_and_equiptments: :decimal,
      prepaid_operating_lease_rentals: :decimal,
      intangible_assets: :decimal,
      deffered_tax: :decimal,
      inventories: :decimal,
      trade_and_other_receivables: :decimal,
      cash_at_bank_and_in_hand: :decimal,
      trade_and_other_payables: :decimal,
      current_tax: :decimal
    }.each do |col, type|
      add_column :balance_sheets, col, type unless column_exists?(:balance_sheets, col)
    end

    # Profit and Loss Accounts
    {
      sales: :decimal,
      cost_of_sales: :decimal,
      other_operating_income: :decimal,
      administrative_expenses: :decimal,
      other_operating_expenses: :decimal,
      operating_profit: :decimal,
      finance_cost: :decimal,
      profit_before_tax: :decimal,
      tax: :decimal,
      net_profit_for_the_year: :decimal
    }.each do |col, type|
      add_column :profit_and_loss_accounts, col, type unless column_exists?(:profit_and_loss_accounts, col)
    end

    # Cash Flows
    {
      profit_before_income_tax: :decimal,
      depreciation_on_property_plant_and_equiptments: :decimal,
      profit_on_disposal: :decimal,
      amortisation_of_prepaid_lease: :decimal,
      amortisation_of_intangible_assets: :decimal,
      interest_expense: :decimal,
      operating_profit_before_working_capital_changes: :decimal,
      inventories: :decimal,
      trade_and_other_recievables: :decimal,
      trade_and_other_payables: :decimal,
      cash_generated_from_operations: :decimal,
      tax: :decimal,
      interest_paid: :decimal,
      purchase_of_property_plant_and_equiptments: :decimal,
      purchase_of_prepaid_operating_lease_rentals: :decimal,
      proceeds_from_sale_of_property_plant_and_equiptments: :decimal,
      intangible_assets: :decimal,
      interest_income: :decimal,
      proceeds_from_issue_of_share_capital: :decimal,
      proceeds_from_borrowing: :decimal,
      repayments_of_borrowing: :decimal,
      net_decrease_in_cash_and_cash_equivalents: :decimal,
      cash_and_cash_equivalent_at_1st_january: :decimal,
      cash_and_cash_equivalent_at_31st_december: :decimal
    }.each do |col, type|
      add_column :cash_flows, col, type unless column_exists?(:cash_flows, col)
    end
  end
end
