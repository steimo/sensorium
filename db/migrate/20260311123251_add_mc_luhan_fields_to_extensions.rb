class AddMcLuhanFieldsToExtensions < ActiveRecord::Migration[8.1]
  def change
    add_column :extensions, :temperature, :string
    add_column :extensions, :enhances, :text
    add_column :extensions, :obsolesces, :text
    add_column :extensions, :retrieves, :text
    add_column :extensions, :reverses, :text
  end
end
