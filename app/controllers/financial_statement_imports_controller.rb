# frozen_string_literal: true

class FinancialStatementImportsController < ApplicationController
  before_action :authorize_import

  def new
  end

  def create
    unless params[:file].present?
      flash.now[:alert] = "Please select an Excel file (.xls or .xlsx) to upload."
      return render :new, status: :unprocessable_entity
    end

    result = FinancialStatementImportService.new(params[:file]).call

    if result.success?
      flash[:notice] = "Financial statements successfully imported for #{result.company.name}! All associated entities (Director Report, Auditor Report, Balance Sheet, Profit & Loss Account, Cash Flow Statement, and Principal Activity) have been created."
      redirect_to company_url(result.company)
    else
      flash.now[:alert] = result.errors.join(", ")
      render :new, status: :unprocessable_entity
    end
  end

  private

  def authorize_import
    authorize! :manage, :financial_statement_import
  end
end
