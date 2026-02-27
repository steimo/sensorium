module DashboardHelper
  def date_nav_title_parts(date)
    if date == Date.current
      {before: "", label: "Today's", after: "Balance"}
    else
      {before: "Balance for", label: date.strftime("%b %-d, %Y"), after: ""}
    end
  end
end
