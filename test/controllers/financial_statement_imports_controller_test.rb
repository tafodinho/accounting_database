# frozen_string_literal: true

require "test_helper"

class FinancialStatementImportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @regular_user = users(:two)
    @sample_file = Rails.root.join("app/assets/files/1.01 signed financial statements.xls").to_s
  end

  test "redirects unauthenticated user to login" do
    get new_financial_statement_import_url
    assert_redirected_to new_user_session_url
  end

  test "denies access to non-admin user" do
    sign_in @regular_user
    get new_financial_statement_import_url
    assert_redirected_to root_url
    assert_equal "You are not authorized to access this page.", flash[:alert]
  end

  test "renders new upload form for admin user" do
    sign_in @admin
    get new_financial_statement_import_url
    assert_response :success
    assert_select "h1", "Upload Signed Financial Statement"
    assert_select "form[action=?]", financial_statement_imports_path
  end

  test "handles missing file upload gracefully" do
    sign_in @admin
    post financial_statement_imports_url, params: {}
    assert_response :unprocessable_entity
    assert_includes flash[:alert], "Please select an Excel file"
  end

  test "processes valid signed financial statement upload and creates entities" do
    sign_in @admin
    uploaded_file = fixture_file_upload(@sample_file, "application/vnd.ms-excel")

    assert_difference -> { Company.count } => 1,
                      -> { DirectorReport.count } => 1,
                      -> { AuditorReport.count } => 1,
                      -> { ProfitAndLossAccount.count } => 1,
                      -> { BalanceSheet.count } => 1,
                      -> { CashFlow.count } => 1,
                      -> { PrincipalActivity.count } => 1 do
      post financial_statement_imports_url, params: { file: uploaded_file }
    end

    company = Company.find_by(name: "Model File Limited")
    assert_not_nil company
    assert_redirected_to company_url(company)
    assert_includes flash[:notice], "Financial statements successfully imported"
  end

  test "loads motor admin dashboard without error" do
    sign_in @admin
    get "/dashboard"
    assert_response :success
  end
end
