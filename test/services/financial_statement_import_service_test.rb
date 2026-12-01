# frozen_string_literal: true

require "test_helper"

class FinancialStatementImportServiceTest < ActiveSupport::TestCase
  setup do
    @sample_file = Rails.root.join("app/assets/files/1.01 signed financial statements.xls").to_s
  end

  test "imports signed financial statement workbook successfully" do
    result = FinancialStatementImportService.new(@sample_file).call

    assert result.success?, "Expected import to succeed, got errors: #{result.errors.inspect}"

    # Company assertions
    assert_not_nil result.company
    assert_equal "Model File Limited", result.company.name
    assert_includes result.company.registered_office, "Moi Avenue"
    assert_includes result.company.advocates, "Ukweli & Co."
    assert_includes result.company.principal_activities, "hardware, electrical"
    assert_equal "John Kamau", result.company.manager

    # Principal Activity assertions
    assert_not_nil result.principal_activity
    assert_includes result.principal_activity.activity, "hardware, electrical"

    # Director Report assertions
    assert_not_nil result.director_report
    assert_equal result.company.id, result.director_report.company_id
    assert_equal "John Kamau", result.director_report.director_1
    assert_not_empty result.director_report.body

    # Auditor Report assertions
    assert_not_nil result.auditor_report
    assert_equal result.company.id, result.auditor_report.company_id
    assert_includes result.auditor_report.auditor, "Bidii & Co."
    assert_includes result.auditor_report.opinion, "true and fair view"

    # Profit and Loss Account assertions
    assert_not_nil result.profit_and_loss_account
    assert_equal result.company.id, result.profit_and_loss_account.company_id
    assert_equal BigDecimal("199425956.0"), result.profit_and_loss_account.sales
    assert_equal BigDecimal("21464425.0"), result.profit_and_loss_account.gross_profit
    assert_equal BigDecimal("3781129.0"), result.profit_and_loss_account.net_profit_for_the_year

    # Balance Sheet assertions
    assert_not_nil result.balance_sheet
    assert_equal result.company.id, result.balance_sheet.company_id
    assert_equal BigDecimal("500000.0"), result.balance_sheet.share_capital
    assert_in_delta 6269555.0, result.balance_sheet.borrowings.to_f, 1.0

    # Cash Flow assertions
    assert_not_nil result.cash_flow
    assert_equal result.company.id, result.cash_flow.company_id
    assert_equal BigDecimal("5516975.0"), result.cash_flow.profit_before_income_tax
    assert_equal BigDecimal("3058805.0"), result.cash_flow.net_cash_flow_from_operating_activities
  end

  test "handles UploadedFile objects" do
    uploaded_file = Rack::Test::UploadedFile.new(@sample_file, "application/vnd.ms-excel")
    result = FinancialStatementImportService.new(uploaded_file).call

    assert result.success?
    assert_equal "Model File Limited", result.company.name
  end

  test "fails gracefully for invalid file extension" do
    temp_file = Tempfile.new(["bad_file", ".pdf"])
    temp_file.write("not an excel file")
    temp_file.close

    result = FinancialStatementImportService.new(temp_file.path).call

    assert_not result.success?
    assert_includes result.errors.first, "Invalid file type"
  ensure
    temp_file.unlink
  end

  test "fails gracefully when file does not exist" do
    result = FinancialStatementImportService.new("/path/to/nonexistent/file.xls").call

    assert_not result.success?
    assert_includes result.errors.first, "does not exist"
  end
end
