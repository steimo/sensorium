class CreateImpacts < ActiveRecord::Migration[8.1]
  def change
    create_table :impacts do |t|
      t.references :extension, null: false, foreign_key: true
      t.references :sense, null: false, foreign_key: true

      t.boolean :primary, default: false, null: false, comment: "Marks the primary sense for this extension"

      t.timestamps
    end
    add_index :impacts, [ :extension_id, :sense_id ], unique: true
  end
end
