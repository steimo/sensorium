class ConvertDurationToSeconds < ActiveRecord::Migration[8.1]
  def up
    Activity.update_all("duration = duration * 60")
  end

  def down
    Activity.update_all("duration = duration / 60")
  end
end
