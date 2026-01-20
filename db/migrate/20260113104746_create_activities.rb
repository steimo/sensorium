class CreateActivities < ActiveRecord::Migration[8.1]
  def change
    create_table :activities do |t|
      t.references :user, null: false, foreign_key: true
      t.references :extension, null: false, foreign_key: true
      t.references :sense, null: false, foreign_key: true

      t.integer :duration, null: false, default: 0
      t.date :occurred_on, null: false
      t.text :notes

      t.timestamps
    end

    add_index :activities, [ :user_id, :occurred_on ]
  end
end
