# db/seeds.rb

# Load Rails environment
require_relative "../config/environment"
require 'faker'
require 'roo'
require 'roo-xls'

# Define method to generate random data for each table
  User.create(
    email: "admin@admin.com",
    password: "Hacker@111",
    admin: true
  )
  User.create(
    email: "user@user.com",
    password: "Hacker@111",
    admin: false
  )
  # Generate data for companies
  # 20.times do 
  #   company = Company.create(
  #     name: Faker::Company.name,
  #     address: Faker::Address.full_address,
  #     principal_activities: Faker::Lorem.words(number: 4).join(" "),
  #     # advocates: Faker::Name.name,
  #     # registered_office: Faker::Address.full_address
  #   )
  #   # Generate data for director_reports
  #   10.times do 
  #     DirectorReport.create(
  #       body: Faker::Lorem.paragraph,
  #       date_of_report: Faker::Date.backward(days: 365),
  #       company_id: company.id,
  #       director_1: Faker::Name.name,
  #       director_2: Faker::Name.name
  #     )
  #   end

  #    # Generate data for profit_and_loss_accounts
  #   10.times do 
  #     ProfitAndLossAccount.create(
  #       # sales: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       # cost_of_sales: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       gross_profit: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       # other_operating_income: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       # administrative_expenses: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       # other_operating_expenses: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       # operating_profit: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       finance_cost: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       profit_before_tax: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       tax: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       net_profit_for_the_year: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       date_of_report: Faker::Date.backward(days: 365),
  #       company_id: company.id
  #     )
  #   end

  #   # Generate data for auditor_reports
  #   10.times do 
  #     AuditorReport.create(
  #       title: Faker::Lorem.sentence,
  #       sub_title: Faker::Lorem.sentence,
  #       body: Faker::Lorem.paragraph,
  #       opinion: ["Positive", "Negative", "Neutral"].sample,
  #       auditor: Faker::Name.name,
  #       date_of_report: Faker::Date.backward(days: 365),
  #       company_id: company.id
  #     )
  #   end

  #   # Generate data for balance_sheets
  #   10.times do 
  #     BalanceSheet.create(
  #       share_capital: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       retained_earnings: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       shareholder_funds: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       borrowings: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       property_and_equiptments: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       prepaid_operating_lease_rentals: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       intangible_assets: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       deffered_tax: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       inventories: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       trade_and_other_receivables: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       cash_at_bank_and_in_hand: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       trade_and_other_payables: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       current_tax: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       date_of_report: Faker::Date.backward(days: 365),
  #       company_id: company.id
  #     )
  #   end

  #   10.times do 
  #     CashFlow.create(
  #       profit_before_income_tax: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       depreciation_on_property_plant_and_equiptments: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       profit_on_disposal: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       amortisation_of_prepaid_lease: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       amortisation_of_intangible_assets: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       interest_expense: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       operating_profit_before_working_capital_changes: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       inventories: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       trade_and_other_recievables: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       trade_and_other_payables: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       cash_generated_from_operations: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       tax: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       interest_paid: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       net_cash_generated_from_operating_activities: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       purchase_of_property_plant_and_equiptments: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       purchase_of_prepaid_operating_lease_rentals: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       proceeds_from_sale_of_property_plant_and_equiptments: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       intangible_assets: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       interest_income: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       net_cash_used_in_investing_activities: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       proceeds_from_issue_of_share_capital: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       proceeds_from_borrowing: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       repayments_of_borrowing: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       net_cash_generated_from_financial_activities: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       net_decrease_in_cash_and_cash_equivalents: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       cash_and_cash_equivalent_at_1st_january: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       cash_and_cash_equivalent_at_31st_december: Faker::Number.decimal(l_digits: 6, r_digits: 2),
  #       company_id: company.id
  #     )
  #   end
  # end

def process_xls(file_path, column_index)
  xlsx = Roo::Excelx.new(file_path)
  unique_elements = []
  # Iterate through each row and collect unique elements from the specified column
  xlsx.each_with_index do |row, _index|
    next if _index == 0
    Company.find_or_create_by!(NIU: row[3].to_s.strip) do |c|
      c.name               = row[1].to_s.strip
      c.manager            = row[2].to_s.strip
      c.principal_activities = row[4].to_s.strip
      c.regime             = row[8].to_s.strip
      c.CGA                = row[10].to_s.strip
      c.location           = row[12].to_s.strip
    end
    cell_value = row[column_index].to_s.strip
    elements_in_cell = cell_value.split(/[+,\/;-]/)

    elements_in_cell.each do |element|
      element = element.strip
      unique_elements << element unless unique_elements.include?(element) || element == ""
    end
  end

  puts unique_elements
  # Insert unique elements into the database
  unique_elements.each do |element|
    PrincipalActivity.find_or_create_by!(activity: element)
  end
end

file_path = 'app/assets/files/ListeContribuablesAdhérentsCGA_08-08-2023_13.42.42.xlsx'
column_index = 4 # Assuming the column you want to process is the third column (0-based index)
process_xls(file_path, column_index)

# Seed financial statements for 4 random existing companies
companies = Company.order("RANDOM()").limit(4)

if companies.size < 4
  puts "Warning: fewer than 4 companies found (#{companies.size}). Seeding for available companies only."
end

companies.each do |company|
  CashFlow.create!(
    company_id: company.id,
    net_cash_as_at_january_1st:                                    Faker::Number.decimal(l_digits: 6, r_digits: 2),
    global_self_financing_capacity:                                Faker::Number.decimal(l_digits: 6, r_digits: 2),
    OOA_current_assets:                                            Faker::Number.decimal(l_digits: 5, r_digits: 2),
    variation_of_stocks:                                           Faker::Number.decimal(l_digits: 5, r_digits: 2),
    variation_of_customers_and_other_debtors:                      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    variation_of_current_liabilities:                              Faker::Number.decimal(l_digits: 5, r_digits: 2),
    net_cash_flow_from_operating_activities:                       Faker::Number.decimal(l_digits: 6, r_digits: 2),
    cash_outflow_from_acquisition_of_financial_fixed_assets:       Faker::Number.decimal(l_digits: 6, r_digits: 2),
    cash_outflow_from_acquisition_of_intangible_fixed_assets:      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    cash_outflow_from_acquisition_of_tangible_fixed_assets:        Faker::Number.decimal(l_digits: 6, r_digits: 2),
    cash_inflow_from_disposal_of_intangible_and_tangible_fixed_asse: Faker::Number.decimal(l_digits: 5, r_digits: 2),
    cash_inflow_from_disposal_of_financial_fixed_assets:           Faker::Number.decimal(l_digits: 5, r_digits: 2),
    net_cash_flow_from_investing_activities:                       Faker::Number.decimal(l_digits: 6, r_digits: 2),
    increase_of_capacity_by_new_contributions:                     Faker::Number.decimal(l_digits: 6, r_digits: 2),
    investing_subventions_received:                                Faker::Number.decimal(l_digits: 5, r_digits: 2),
    reductions_in_capital:                                         Faker::Number.decimal(l_digits: 5, r_digits: 2),
    divedents_paid:                                                Faker::Number.decimal(l_digits: 5, r_digits: 2),
    net_cash_flows_from_owners_equity:                             Faker::Number.decimal(l_digits: 6, r_digits: 2),
    acquisition_of_loans:                                          Faker::Number.decimal(l_digits: 6, r_digits: 2),
    reimbursements_of_loans_and_other_financial_debts:             Faker::Number.decimal(l_digits: 6, r_digits: 2),
    net_cash_flows_from_creditors_equity:                          Faker::Number.decimal(l_digits: 6, r_digits: 2),
    net_cash_flows_from_financing_activities:                      Faker::Number.decimal(l_digits: 6, r_digits: 2),
    variation_of_net_cash_for_the_year:                            Faker::Number.decimal(l_digits: 5, r_digits: 2),
    net_cash_as_at_december_31st:                                  Faker::Number.decimal(l_digits: 6, r_digits: 2)
  )

  BalanceSheet.create!(
    company_id: company.id,
    date_of_report:                                                Faker::Date.backward(days: 365),
    development_and_prospection_expenses:                          Faker::Number.decimal(l_digits: 6, r_digits: 2),
    patents_licenses_software_and_similar_right:                   Faker::Number.decimal(l_digits: 6, r_digits: 2),
    goodwill_and_leasehold_right:                                  Faker::Number.decimal(l_digits: 6, r_digits: 2),
    other_intangible_fixed_assets:                                 Faker::Number.decimal(l_digits: 5, r_digits: 2),
    land:                                                          Faker::Number.decimal(l_digits: 7, r_digits: 2),
    building:                                                      Faker::Number.decimal(l_digits: 7, r_digits: 2),
    fittings_fixtures_and_installations:                           Faker::Number.decimal(l_digits: 6, r_digits: 2),
    equiptment_furniture_and_livestock_assets:                     Faker::Number.decimal(l_digits: 6, r_digits: 2),
    transport_equipment:                                           Faker::Number.decimal(l_digits: 6, r_digits: 2),
    advances_and_payments_on_accounts_for_fixed_assets:            Faker::Number.decimal(l_digits: 5, r_digits: 2),
    equity_and_securities:                                         Faker::Number.decimal(l_digits: 6, r_digits: 2),
    other_financial_fixed_assets:                                  Faker::Number.decimal(l_digits: 5, r_digits: 2),
    total_fixed_assets:                                            Faker::Number.decimal(l_digits: 7, r_digits: 2),
    OOA_current_assets:                                            Faker::Number.decimal(l_digits: 5, r_digits: 2),
    stock_and_stock_in_process:                                    Faker::Number.decimal(l_digits: 6, r_digits: 2),
    supplies_and_advances_paid:                                    Faker::Number.decimal(l_digits: 5, r_digits: 2),
    customers:                                                     Faker::Number.decimal(l_digits: 6, r_digits: 2),
    other_debtors:                                                 Faker::Number.decimal(l_digits: 5, r_digits: 2),
    total_current_assets:                                          Faker::Number.decimal(l_digits: 7, r_digits: 2),
    marketable_securities:                                         Faker::Number.decimal(l_digits: 5, r_digits: 2),
    values_to_be_collected:                                        Faker::Number.decimal(l_digits: 5, r_digits: 2),
    banks_giro_banks_cash_and_related_items:                       Faker::Number.decimal(l_digits: 6, r_digits: 2),
    total_cash_assets:                                             Faker::Number.decimal(l_digits: 6, r_digits: 2),
    probable_exchange_loss:                                        Faker::Number.decimal(l_digits: 4, r_digits: 2),
    assets_grand_total:                                            Faker::Number.decimal(l_digits: 8, r_digits: 2),
    capital:                                                       Faker::Number.decimal(l_digits: 7, r_digits: 2),
    shareholders_uncalledup_capital:                               Faker::Number.decimal(l_digits: 6, r_digits: 2),
    premiums_related_to_share_capital:                             Faker::Number.decimal(l_digits: 6, r_digits: 2),
    revaluation_variance:                                          Faker::Number.decimal(l_digits: 5, r_digits: 2),
    unavailable_reserves:                                          Faker::Number.decimal(l_digits: 5, r_digits: 2),
    free_reserves:                                                 Faker::Number.decimal(l_digits: 5, r_digits: 2),
    brought_forward:                                               Faker::Number.decimal(l_digits: 6, r_digits: 2),
    net_income_of_the_period:                                      Faker::Number.decimal(l_digits: 6, r_digits: 2),
    investment_subventions:                                        Faker::Number.decimal(l_digits: 5, r_digits: 2),
    regulated_provisions:                                          Faker::Number.decimal(l_digits: 5, r_digits: 2),
    total_owners_equity_and_related_resources:                     Faker::Number.decimal(l_digits: 7, r_digits: 2),
    loans_and_related_financial_liabilities:                       Faker::Number.decimal(l_digits: 7, r_digits: 2),
    leasing_and_acquisition_liabilities:                           Faker::Number.decimal(l_digits: 6, r_digits: 2),
    provisions_for_risks_and_expenses:                             Faker::Number.decimal(l_digits: 5, r_digits: 2),
    total_financial_liabilities_and_related_resources:             Faker::Number.decimal(l_digits: 7, r_digits: 2),
    total_permanent_resources:                                     Faker::Number.decimal(l_digits: 8, r_digits: 2),
    OOA_current_liabilities:                                       Faker::Number.decimal(l_digits: 5, r_digits: 2),
    customers_advances_received:                                   Faker::Number.decimal(l_digits: 5, r_digits: 2),
    operating_suppliers:                                           Faker::Number.decimal(l_digits: 6, r_digits: 2),
    fiscal_and_social_liabilities:                                 Faker::Number.decimal(l_digits: 6, r_digits: 2),
    other_liabilities:                                             Faker::Number.decimal(l_digits: 5, r_digits: 2),
    provision_for_short_term_risks:                                Faker::Number.decimal(l_digits: 5, r_digits: 2),
    total_current_liabilities:                                     Faker::Number.decimal(l_digits: 7, r_digits: 2),
    banks_discounting_credit:                                      Faker::Number.decimal(l_digits: 6, r_digits: 2),
    banks_financial_establishment_and_cash_advances:               Faker::Number.decimal(l_digits: 6, r_digits: 2),
    total_cash_liabilities:                                        Faker::Number.decimal(l_digits: 6, r_digits: 2),
    probable_exchange_gain:                                        Faker::Number.decimal(l_digits: 4, r_digits: 2),
    liabilities_grand_total:                                       Faker::Number.decimal(l_digits: 8, r_digits: 2)
  )

  ProfitAndLossAccount.create!(
    company_id: company.id,
    date_of_report:                                                      Faker::Date.backward(days: 365),
    sales_of_goods:                                                      Faker::Number.decimal(l_digits: 7, r_digits: 2),
    purchases_of_goods:                                                  Faker::Number.decimal(l_digits: 6, r_digits: 2),
    variation_stocks_of_goods:                                           Faker::Number.decimal(l_digits: 5, r_digits: 2),
    gross_profit:                                                        Faker::Number.decimal(l_digits: 7, r_digits: 2),
    sales_of_manufactured_products:                                      Faker::Number.decimal(l_digits: 7, r_digits: 2),
    works_and_services_sold:                                             Faker::Number.decimal(l_digits: 6, r_digits: 2),
    accessory_revenues:                                                  Faker::Number.decimal(l_digits: 5, r_digits: 2),
    turnover:                                                            Faker::Number.decimal(l_digits: 8, r_digits: 2),
    stored_production:                                                   Faker::Number.decimal(l_digits: 5, r_digits: 2),
    self_constructed_assets:                                             Faker::Number.decimal(l_digits: 5, r_digits: 2),
    operating_subvention:                                                Faker::Number.decimal(l_digits: 5, r_digits: 2),
    other_revenues:                                                      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    transfer_of_operating_expenses:                                      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    purchases_of_raw_material_and_related_stores:                        Faker::Number.decimal(l_digits: 6, r_digits: 2),
    variation_of_stock_of_raw_materials_and_related_store:               Faker::Number.decimal(l_digits: 5, r_digits: 2),
    other_purchases:                                                     Faker::Number.decimal(l_digits: 5, r_digits: 2),
    variation_of_stock_of_other_supplies:                                Faker::Number.decimal(l_digits: 4, r_digits: 2),
    transport:                                                           Faker::Number.decimal(l_digits: 5, r_digits: 2),
    external_services:                                                   Faker::Number.decimal(l_digits: 6, r_digits: 2),
    taxes_and_rates:                                                     Faker::Number.decimal(l_digits: 5, r_digits: 2),
    other_expenses:                                                      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    value_added:                                                         Faker::Number.decimal(l_digits: 7, r_digits: 2),
    personal_expenses:                                                   Faker::Number.decimal(l_digits: 6, r_digits: 2),
    gross_operating_surplus:                                             Faker::Number.decimal(l_digits: 7, r_digits: 2),
    depreciations_impairment_provision_and_investment_subventions_w:     Faker::Number.decimal(l_digits: 5, r_digits: 2),
    depreciations_impairment_losses_and_provision_expenses:              Faker::Number.decimal(l_digits: 5, r_digits: 2),
    operating_profit_and_loss:                                           Faker::Number.decimal(l_digits: 7, r_digits: 2),
    financial_and_related_revenues:                                      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    financial_impairment_and_provision_written_back:                     Faker::Number.decimal(l_digits: 4, r_digits: 2),
    transfer_of_financial_expenses:                                      Faker::Number.decimal(l_digits: 4, r_digits: 2),
    financial_and_related_expenses:                                      Faker::Number.decimal(l_digits: 5, r_digits: 2),
    financial_impairment_and_provision_expenses:                         Faker::Number.decimal(l_digits: 4, r_digits: 2),
    financial_profit_and_loss:                                           Faker::Number.decimal(l_digits: 6, r_digits: 2),
    ordinary_activity_result:                                            Faker::Number.decimal(l_digits: 7, r_digits: 2),
    revenues_from_disposals_of_fixed_assets:                             Faker::Number.decimal(l_digits: 5, r_digits: 2),
    other_revenues_OOA:                                                  Faker::Number.decimal(l_digits: 4, r_digits: 2),
    values_of_disposals_of_fixed_assets:                                 Faker::Number.decimal(l_digits: 5, r_digits: 2),
    other_expenses_OOA:                                                  Faker::Number.decimal(l_digits: 4, r_digits: 2),
    OOA_result:                                                          Faker::Number.decimal(l_digits: 5, r_digits: 2),
    employees_profit_sharing_scheme:                                     Faker::Number.decimal(l_digits: 5, r_digits: 2),
    income_tax:                                                          Faker::Number.decimal(l_digits: 6, r_digits: 2),
    net_income:                                                          Faker::Number.decimal(l_digits: 7, r_digits: 2)
  )

  puts "Seeded financial statements for: #{company.name}"
end