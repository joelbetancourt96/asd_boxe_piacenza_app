class NewsController < ApplicationController
  UPCOMING_LIMIT = 5

  def index
    today = Date.current
    visible = NewsPost.visible.with_attached_images
    past_event = visible.where("event_date < ?", today).order(event_date: :desc, id: :desc).first
    upcoming = visible.where("event_date >= ?", today).order(event_date: :asc, id: :asc).limit(UPCOMING_LIMIT)

    @news_posts = (past_event ? [ past_event ] : []) + upcoming.to_a
  end
end
