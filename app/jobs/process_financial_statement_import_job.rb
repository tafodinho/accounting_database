# frozen_string_literal: true

class ProcessFinancialStatementImportJob < ApplicationJob
  queue_as :default

  def perform(import_id)
    import = FinancialStatementImport.find_by(id: import_id)
    return unless import

    import.process_file
  end
end
