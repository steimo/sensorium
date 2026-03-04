class ReplaceOccurredOnWithStartedAtAndEndedAt < ActiveRecord::Migration[8.1]
  def change
    add_column :activities, :started_at, :datetime, null: false
    add_column :activities, :ended_at, :datetime, null: false

    remove_index :activities, [:user_id, :occurred_on]
    remove_column :activities, :occurred_on, :date

    add_index :activities, [:user_id, :started_at, :ended_at]
  end
end
