# frozen_string_literal: true

require "roo"
require "roo-xls"

class FinancialStatementImportService
  Result = Struct.new(
    :success,
    :company,
    :director_report,
    :auditor_report,
    :profit_and_loss_account,
    :balance_sheet,
    :cash_flow,
    :principal_activity,
    :errors,
    keyword_init: true
  ) do
    def success?
      success == true
    end
  end

  def initialize(file_or_path)
    @file_or_path = file_or_path
    @errors = []
  end

  def call
    file_path = resolve_file_path(@file_or_path)
    return failure_result(@errors) unless file_path

    spreadsheet = open_spreadsheet(file_path)
    return failure_result(@errors) unless spreadsheet

    process_workbook(spreadsheet)
  rescue StandardError => e
    failure_result(["Failed to process file: #{e.message}"])
  end

  private

  def resolve_file_path(target)
    if target.respond_to?(:tempfile)
      # ActionDispatch::Http::UploadedFile or Rack::Test::UploadedFile
      validate_extension(target.original_filename) ? target.tempfile.path : nil
    elsif target.respond_to?(:path)
      # File or Tempfile
      name = target.respond_to?(:original_filename) ? target.original_filename : target.path
      validate_extension(name) ? target.path : nil
    elsif target.is_a?(String)
      unless File.exist?(target)
        @errors << "File does not exist at path: #{target}"
        return nil
      end
      validate_extension(target) ? target : nil
    else
      @errors << "Invalid file object provided: #{target.class}"
      nil
    end
  end

  def validate_extension(filename)
    ext = File.extname(filename.to_s).downcase
    if [".xls", ".xlsx"].include?(ext)
      true
    else
      @errors << "Invalid file type '#{ext}'. Please upload an Excel file (.xls or .xlsx)."
      false
    end
  end

  def open_spreadsheet(path)
    ext = File.extname(path).downcase
    # Explicitly specify extension for tempfiles that may lack standard extension
    extension_symbol = ext == ".xlsx" ? :xlsx : :xls
    Roo::Spreadsheet.open(path, extension: extension_symbol)
  rescue StandardError => e
    @errors << "Unable to open spreadsheet: #{e.message}"
    nil
  end

  def process_workbook(xls)
    sheets_map = discover_sheets(xls)

    ActiveRecord::Base.transaction do
      company = import_company(xls, sheets_map)
      principal_activity = import_principal_activity(company)
      director_report = import_director_report(xls, sheets_map, company)
      auditor_report = import_auditor_report(xls, sheets_map, company)
      profit_and_loss = import_profit_and_loss(xls, sheets_map, company)
      balance_sheet = import_balance_sheet(xls, sheets_map, company)
      cash_flow = import_cash_flow(xls, sheets_map, company)

      Result.new(
        success: true,
        company: company,
        director_report: director_report,
        auditor_report: auditor_report,
        profit_and_loss_account: profit_and_loss,
        balance_sheet: balance_sheet,
        cash_flow: cash_flow,
        principal_activity: principal_activity,
        errors: []
      )
    end
  rescue ActiveRecord::RecordInvalid => e
    failure_result(["Validation failed: #{e.record.errors.full_messages.join(', ')}"])
  rescue StandardError => e
    failure_result(["Error saving records: #{e.message}"])
  end

  def discover_sheets(xls)
    sheet_names = xls.sheets
    {
      co_info: sheet_names.find { |s| s =~ /co.*info/i || s =~ /^info/i },
      dir_rpt: sheet_names.find { |s| s =~ /dir.*rpt/i || s =~ /director.*report/i },
      audit_rpt: sheet_names.find { |s| s =~ /audit.*rpt/i || s =~ /auditor.*report/i },
      p_and_l: sheet_names.find { |s| s =~ /^p&l$/i || s =~ /profit.*loss/i },
      bs: sheet_names.find { |s| s =~ /^bs$/i || s =~ /balance.*sheet/i },
      cash_flow: sheet_names.find { |s| s =~ /cash.*flow/i }
    }
  end

  def import_company(xls, sheets)
    co_sheet = sheets[:co_info]
    dir_sheet = sheets[:dir_rpt]

    name = extract_company_name(xls, co_sheet) || extract_company_name(xls, dir_sheet) || "Unnamed Company"
    reg_office = co_sheet ? extract_section(xls, co_sheet, /registered office/i, /auditors|bankers|advocates/i) : nil
    advocates = co_sheet ? extract_section(xls, co_sheet, /advocates/i, /bankers|auditors|secretaries/i) : nil
    directors = co_sheet ? extract_section(xls, co_sheet, /board of directors/i, /company secretaries|registered office/i) : nil
    lead_director = directors.to_s.split(",").first&.strip

    principal_activities = dir_sheet ? extract_principal_activity_text(xls, dir_sheet) : nil

    company = Company.find_or_initialize_by(name: name)
    company.registered_office = reg_office if reg_office.present?
    company.address = reg_office if reg_office.present? && company.address.blank?
    company.advocates = advocates if advocates.present?
    company.manager = lead_director if lead_director.present? && company.manager.blank?
    company.principal_activities = principal_activities if principal_activities.present?
    company.save!
    company
  end

  def import_principal_activity(company)
    return nil if company.principal_activities.blank?

    PrincipalActivity.find_or_create_by!(activity: company.principal_activities.strip)
  end

  def import_director_report(xls, sheets, company)
    sheet_name = sheets[:dir_rpt]
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    body_lines = []
    director_1 = nil
    director_2 = nil
    date_of_report = nil

    # Extract directors from board if present
    co_sheet = sheets[:co_info]
    if co_sheet
      directors_list = extract_section(xls, co_sheet, /board of directors/i, /company secretaries|registered office/i).to_s.split(",").map(&:strip)
      director_1 = directors_list[0]
      director_2 = directors_list[1]
    end

    xls.default_sheet = sheet_name
    (1..xls.last_row).each do |r|
      c1 = xls.cell(r, 1).to_s.strip
      next if c1.empty?

      if c1 =~ /By order of the board/i
        lead = xls.cell(r + 3, 1).to_s.strip
        director_1 = lead if lead.present?
      end

      if c1 =~ /\d+(?:st|nd|rd|th)?\s+[A-Za-z]+\s+\d{4}/i && r > 25
        date_of_report = c1
      end

      body_lines << c1 if r >= 5 && r <= 28
    end

    date_of_report ||= extract_report_date(xls, sheet_name)

    report = DirectorReport.find_or_initialize_by(company_id: company.id, date_of_report: date_of_report.to_s)
    report.director_1 = director_1 if director_1.present?
    report.director_2 = director_2 if director_2.present?
    report.body = body_lines.join("\n\n") if body_lines.any?
    report.save!
    report
  end

  def import_auditor_report(xls, sheets, company)
    sheet_name = sheets[:audit_rpt]
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    title = nil
    sub_title = nil
    opinion = nil
    auditor = nil
    date_of_report = nil
    body_lines = []

    (1..xls.last_row).each do |r|
      c1 = xls.cell(r, 1).to_s.strip
      next if c1.empty?

      if c1 =~ /^report of the independent auditors/i
        title = c1
      elsif c1 =~ /^to the members of/i
        sub_title = c1
      elsif c1 =~ /^opinion$/i
        op_text = xls.cell(r + 2, 1).to_s.strip
        opinion = op_text if op_text.present?
      elsif c1 =~ /Certified Public Accountants/i
        auditor = [xls.cell(r - 1, 1).to_s.strip, c1].reject(&:empty?).join(", ")
      elsif c1 =~ /\d+(?:st|nd|rd|th)?\s+[A-Za-z]+\s+\d{4}/i && r > 30
        date_of_report = c1
      end

      body_lines << c1 if r >= 11 && r <= 36
    end

    date_of_report ||= extract_report_date(xls, sheet_name)

    report = AuditorReport.find_or_initialize_by(company_id: company.id, date_of_report: date_of_report.to_s)
    report.title = title || "Report of the Independent Auditors"
    report.sub_title = sub_title
    report.auditor = auditor
    report.opinion = opinion
    report.body = body_lines.join("\n\n") if body_lines.any?
    report.save!
    report
  end

  def import_profit_and_loss(xls, sheets, company)
    sheet_name = sheets[:p_and_l]
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    report_date = extract_parsed_date(xls, sheet_name)

    p_and_l = ProfitAndLossAccount.find_or_initialize_by(
      company_id: company.id,
      date_of_report: report_date
    )

    p_and_l.sales                   = parse_numeric(find_cell_after_label(xls, /^sales$/i))
    p_and_l.cost_of_sales           = parse_numeric(find_cell_after_label(xls, /^cost of sales$/i))
    p_and_l.gross_profit            = parse_numeric(find_cell_after_label(xls, /^gross profit$/i))
    p_and_l.other_operating_income  = parse_numeric(find_cell_after_label(xls, /^other operating income$/i))
    p_and_l.administrative_expenses = parse_numeric(find_cell_after_label(xls, /^administrative expenses$/i))
    p_and_l.other_operating_expenses= parse_numeric(find_cell_after_label(xls, /^other operating expenses$/i))
    p_and_l.operating_profit        = parse_numeric(find_cell_after_label(xls, /^operating profit/i))
    p_and_l.finance_cost            = parse_numeric(find_cell_after_label(xls, /^finance costs?$/i))
    p_and_l.profit_before_tax       = parse_numeric(find_cell_after_label(xls, /^profit before tax$/i))
    p_and_l.tax                     = parse_numeric(find_cell_after_label(xls, /^tax$/i))
    p_and_l.net_profit_for_the_year = parse_numeric(find_cell_after_label(xls, /^net profit/i))

    p_and_l.save!
    p_and_l
  end

  def import_balance_sheet(xls, sheets, company)
    sheet_name = sheets[:bs]
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    report_date = extract_parsed_date(xls, sheet_name)

    bs = BalanceSheet.find_or_initialize_by(
      company_id: company.id,
      date_of_report: report_date
    )

    bs.share_capital                 = parse_numeric(find_cell_after_label(xls, /^share capital$/i))
    bs.retained_earnings             = parse_numeric(find_cell_after_label(xls, /^retained earnings$/i))
    bs.shareholder_funds             = parse_numeric(find_cell_after_label(xls, /^shareholders'?\s*funds$/i))
    bs.borrowings                    = parse_numeric(find_cell_after_label(xls, /^borrowings$/i))
    bs.property_and_equiptments      = parse_numeric(find_cell_after_label(xls, /^property,?\s*plant\s*and\s*equipment$/i))
    bs.prepaid_operating_lease_rentals = parse_numeric(find_cell_after_label(xls, /^prepaid operating lease/i))
    bs.intangible_assets             = parse_numeric(find_cell_after_label(xls, /^intangible assets$/i))
    bs.deffered_tax                  = parse_numeric(find_cell_after_label(xls, /^deferred tax$/i))
    bs.inventories                   = parse_numeric(find_cell_after_label(xls, /^inventories$/i))
    bs.trade_and_other_receivables   = parse_numeric(find_cell_after_label(xls, /^trade and other receivables$/i))
    bs.cash_at_bank_and_in_hand      = parse_numeric(find_cell_after_label(xls, /^cash at bank and in hand$/i))
    bs.trade_and_other_payables      = parse_numeric(find_cell_after_label(xls, /^trade and other payables$/i))
    bs.current_tax                   = parse_numeric(find_cell_after_label(xls, /^current tax$/i))

    bs.save!
    bs
  end

  def import_cash_flow(xls, sheets, company)
    sheet_name = sheets[:cash_flow]
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    report_date = extract_parsed_date(xls, sheet_name)

    cf = CashFlow.find_or_initialize_by(
      company_id: company.id
    )

    cf.profit_before_income_tax               = parse_numeric(find_cell_after_label(xls, /^profit before income tax$/i))
    cf.depreciation_on_property_plant_and_equiptments = parse_numeric(find_cell_after_label(xls, /^depreciation on property/i))
    cf.amortisation_of_prepaid_lease          = parse_numeric(find_cell_after_label(xls, /^amortisation of prepaid/i))
    cf.profit_on_disposal                     = parse_numeric(find_cell_after_label(xls, /^profit on disposal$/i))
    cf.amortisation_of_intangible_assets      = parse_numeric(find_cell_after_label(xls, /^amortisation of intangible/i))
    cf.interest_expense                       = parse_numeric(find_cell_after_label(xls, /^interest expense$/i))
    cf.interest_income                        = parse_numeric(find_cell_after_label(xls, /^interest income$/i))
    cf.operating_profit_before_working_capital_changes = parse_numeric(find_cell_after_label(xls, /^operating profit before working/i))
    cf.inventories                            = parse_numeric(find_cell_after_label(xls, /^inventories$/i))
    cf.trade_and_other_recievables            = parse_numeric(find_cell_after_label(xls, /^trade and other receivables$/i))
    cf.trade_and_other_payables               = parse_numeric(find_cell_after_label(xls, /^trade and other payables$/i))
    cf.cash_generated_from_operations         = parse_numeric(find_cell_after_label(xls, /^cash generated from operations$/i))
    cf.tax                                    = parse_numeric(find_cell_after_label(xls, /^tax$/i))
    cf.interest_paid                          = parse_numeric(find_cell_after_label(xls, /^interest paid$/i))
    ops_val = parse_numeric(find_cell_after_label(xls, /^net cash (generated from|from) operating/i))
    cf.net_cash_flow_from_operating_activities = ops_val
    cf.net_cash_generated_from_operating_activities = ops_val

    cf.purchase_of_property_plant_and_equiptments = parse_numeric(find_cell_after_label(xls, /^purchase of property/i))
    cf.purchase_of_prepaid_operating_lease_rentals = parse_numeric(find_cell_after_label(xls, /^purchase of prepaid/i))
    cf.proceeds_from_sale_of_property_plant_and_equiptments = parse_numeric(find_cell_after_label(xls, /^proceeds from sale of property/i))
    cf.intangible_assets                      = parse_numeric(find_cell_after_label(xls, /^intangible assets$/i))

    inv_val = parse_numeric(find_cell_after_label(xls, /^net cash.*investing/i))
    cf.net_cash_flow_from_investing_activities = inv_val
    cf.net_cash_used_in_investing_activities = inv_val

    cf.proceeds_from_issue_of_share_capital   = parse_numeric(find_cell_after_label(xls, /^proceeds from issue of share/i))
    cf.proceeds_from_borrowing                = parse_numeric(find_cell_after_label(xls, /^proceeds from borrowings?$/i))
    cf.repayments_of_borrowing                = parse_numeric(find_cell_after_label(xls, /^repayments? of borrowings?$/i))

    fin_val = parse_numeric(find_cell_after_label(xls, /^net cash.*financing/i))
    cf.net_cash_flows_from_financing_activities = fin_val
    cf.net_cash_generated_from_financial_activities = fin_val
    cf.net_decrease_in_cash_and_cash_equivalents = parse_numeric(find_cell_after_label(xls, /^net (decrease|increase) in cash/i))
    cf.cash_and_cash_equivalent_at_1st_january = parse_numeric(find_cell_after_label(xls, /^cash and cash equivalents at 1st/i))
    cf.cash_and_cash_equivalent_at_31st_december = parse_numeric(find_cell_after_label(xls, /^cash and cash equivalents at 31st/i))

    cf.save!
    cf
  end

  # Helpers

  def extract_company_name(xls, sheet_name)
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    (1..[xls.last_row, 5].min).each do |r|
      val = xls.cell(r, 1).to_s.strip
      if val.present? && val !~ /annual report|financial statements|report of/i
        return val
      end
    end
    nil
  end

  def extract_principal_activity_text(xls, sheet_name)
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    (1..xls.last_row).each do |r|
      c1 = xls.cell(r, 1).to_s.strip
      if c1 =~ /^principal activities$/i
        text = xls.cell(r + 2, 1).to_s.strip
        return text if text.present?
      end
    end
    nil
  end

  def extract_section(xls, sheet_name, start_pattern, end_pattern)
    return "" unless sheet_name

    xls.default_sheet = sheet_name
    lines = []
    recording = false

    (1..xls.last_row).each do |r|
      c1 = xls.cell(r, 1).to_s.strip
      c5 = xls.cell(r, 5).to_s.strip

      if c1 =~ start_pattern
        recording = true
        lines << c5 unless c5.empty?
        next
      end

      if recording
        break if !c1.empty? && c1 =~ end_pattern

        lines << c5 unless c5.empty?
      end
    end

    lines.join(", ")
  end

  def find_cell_after_label(sheet, label_pattern)
    (1..sheet.last_row).each do |r|
      (1..sheet.last_column).each do |c|
        val = sheet.cell(r, c).to_s.strip
        if val =~ label_pattern
          (c + 1..sheet.last_column).reverse_each do |target_c|
            target_val = sheet.cell(r, target_c)
            return target_val if target_val && !target_val.to_s.strip.empty?
          end
        end
      end
    end
    nil
  end

  def extract_report_date(xls, sheet_name)
    return nil unless sheet_name

    xls.default_sheet = sheet_name
    (1..[xls.last_row, 6].min).each do |r|
      c1 = xls.cell(r, 1).to_s.strip
      match = c1.match(/(\d+(?:st|nd|rd|th)?\s+[A-Za-z]+\s+\d{4})/i)
      return match[1] if match
    end
    nil
  end

  def extract_parsed_date(xls, sheet_name)
    date_str = extract_report_date(xls, sheet_name)
    return nil unless date_str

    Date.parse(date_str)
  rescue ArgumentError
    nil
  end

  def parse_numeric(val)
    return nil if val.nil?

    val_str = val.to_s.strip
    return 0.0 if val_str == "-" || val_str.empty?

    # Check for negative accounting format e.g. (1,234.56)
    is_negative = false
    if val_str =~ /\A\((.*)\)\z/
      is_negative = true
      val_str = Regexp.last_match(1).strip
    end

    cleaned = val_str.gsub(/[^\d.-]/, "")
    return nil if cleaned.empty?

    num = BigDecimal(cleaned)
    is_negative ? -num : num
  rescue ArgumentError
    nil
  end

  def failure_result(errors)
    Result.new(
      success: false,
      company: nil,
      director_report: nil,
      auditor_report: nil,
      profit_and_loss_account: nil,
      balance_sheet: nil,
      cash_flow: nil,
      principal_activity: nil,
      errors: errors
    )
  end
end
