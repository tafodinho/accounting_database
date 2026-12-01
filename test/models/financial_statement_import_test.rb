# frozen_string_literal: true

require "test_helper"

class FinancialStatementImportTest < ActiveSupport::TestCase
  setup do
    @sample_file = Rails.root.join("app/assets/files/1.01 signed financial statements.xls").to_s
  end

  test "attaches file and processes statements" do
    import = FinancialStatementImport.new
    import.file.attach(
      io: File.open(@sample_file),
      filename: "1.01 signed financial statements.xls",
      content_type: "application/vnd.ms-excel"
    )
    import.save!

    import.process_file
    import.reload

    assert_equal "completed", import.status
    assert_not_nil import.company
    assert_equal "Model File Limited", import.company.name
    assert_equal "1.01 signed financial statements.xls", import.filename
    assert_nil import.error_message
  end
end
