class RemoveDurationFromActivities < ActiveRecord::Migration[8.1]
  def change
    remove_column :activities, :duration, :integer, default: 0, null: false
  end
end
