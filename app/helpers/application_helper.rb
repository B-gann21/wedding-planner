module ApplicationHelper
  def google_calendar_url(post, event)
    start_time = post.public_send("#{event}_at").utc.strftime("%Y%m%dT%H%M%SZ")
    end_time = post.public_send("#{event}_ends_at").utc.strftime("%Y%m%dT%H%M%SZ")
    "https://calendar.google.com/calendar/render?" + {
      action: "TEMPLATE", text: event.capitalize, dates: "#{start_time}/#{end_time}",
      location: post.location, details: post.body
    }.to_query
  end
end
