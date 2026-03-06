class TimelineService
  attr_reader :user, :year

  def initialize(user, year:)
    @user = user
    @year = year.to_i
  end

  def activity_dates
    @activity_dates ||= user.activities
      .where(started_at: Date.new(year, 1, 1).beginning_of_day..Date.new(year, 12, 31).end_of_day)
      .pluck(:started_at)
      .map(&:to_date)
      .uniq
  end
end
