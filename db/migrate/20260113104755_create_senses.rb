class CreateSenses < ActiveRecord::Migration[8.1]
  def change
    create_table :senses do |t|
      t.references :user, null: false, foreign_key: true

      t.string :name, null: false
      t.string :color
      t.text :description

      t.timestamps
    end

    add_index :senses, [ :user_id, :name ], unique: true
  end
end
