class RemoveCompaniesRegisteredOffice < ActiveRecord::Migration[7.0]
  def change
    remove_column :companies, :registered_office, :string
    remove_column :companies, :advocates, :string
  end
end
