class CreateExtensions < ActiveRecord::Migration[8.1]
  def change
    create_table :extensions do |t|
      t.references :user, null: false, foreign_key: true

      t.string :name, null: false
      t.text :description

      t.timestamps
    end
  end
end
