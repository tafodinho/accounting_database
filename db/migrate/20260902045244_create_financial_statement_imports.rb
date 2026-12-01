class CreateFinancialStatementImports < ActiveRecord::Migration[7.0]
  def change
    create_table :financial_statement_imports do |t|
      t.string :status, default: "pending"
      t.references :company, null: true, foreign_key: true
      t.string :filename
      t.text :error_message

      t.timestamps
    end
  end
end
