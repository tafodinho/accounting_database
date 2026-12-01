# frozen_string_literal: true

class FinancialStatementImport < ApplicationRecord
  belongs_to :company, optional: true
  has_one_attached :file

  validates :file, presence: true, on: :create

  after_create_commit :enqueue_processing

  def enqueue_processing
    ProcessFinancialStatementImportJob.perform_later(id)
  end

  def process_file
    return unless file.attached?
    return if status == "completed"

    file.open do |temp_file|
      ext = File.extname(file.filename.to_s).downcase
      named_temp = Tempfile.new(["financial_statement", ext])
      named_temp.binmode
      named_temp.write(temp_file.read)
      named_temp.flush
      named_temp.rewind

      result = FinancialStatementImportService.new(named_temp.path).call

      if result.success?
        update_columns(
          status: "completed",
          company_id: result.company&.id,
          filename: file.filename.to_s,
          error_message: nil
        )
      else
        update_columns(
          status: "failed",
          filename: file.filename.to_s,
          error_message: result.errors.join(", ")
        )
      end
    ensure
      named_temp&.close
      named_temp&.unlink
    end
  rescue StandardError => e
    update_columns(
      status: "failed",
      error_message: e.message
    )
  end
end
