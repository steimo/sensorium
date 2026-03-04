class ReplaceOccurredOnWithStartedAtAndEndedAt < ActiveRecord::Migration[8.1]
  def change
    add_column :activities, :started_at, :datetime
    add_column :activities, :ended_at, :datetime

    reversible do |dir|
      dir.up do
        execute "UPDATE activities SET started_at = occurred_on"
      end
    end

    change_column_null :activities, :started_at, false

    remove_index :activities, [ :user_id, :occurred_on ]
    remove_column :activities, :occurred_on, :date

    add_index :activities, [ :user_id, :started_at ]
  end
end
