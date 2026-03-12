module ApplicationHelper
  def format_duration(seconds)
    seconds = seconds.to_i
    return "0 sec" if seconds <= 0

    hours = seconds / 3600
    mins  = (seconds % 3600) / 60
    secs  = seconds % 60

    parts = []
    parts << "#{hours} hr"  if hours > 0
    parts << "#{mins} min"  if mins > 0
    parts << "#{secs} sec"  if secs > 0
    parts.join(" ")
  end
end
