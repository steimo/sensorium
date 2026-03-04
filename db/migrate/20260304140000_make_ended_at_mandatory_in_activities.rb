class MakeEndedAtMandatoryInActivities < ActiveRecord::Migration[8.1]
  def change
    # Backfill any existing activities where ended_at is null
    # (set ended_at to started_at so the NOT NULL constraint can be applied)
    Activity.where(ended_at: nil).find_each do |activity|
      activity.update_columns(ended_at: activity.started_at)
    end

    change_column_null :activities, :ended_at, false
  end
end
