module ApplicationHelper
  def active_nav_classes(active)
    if active
      "text-[var(--foreground-color-titles)] underline decoration-2 underline-offset-4"
    else
      "text-[var(--foreground-color)] hover:text-[var(--foreground-color-titles)]"
    end
  end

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
