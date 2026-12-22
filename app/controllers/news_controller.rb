class NewsController < ApplicationController
  PER_PAGE = 6

  def index
    @total_count = NewsPost.count
    @total_pages = [ (@total_count / PER_PAGE.to_f).ceil, 1 ].max
    @page = params[:page].to_i
    @page = 1 if @page < 1
    @page = @total_pages if @page > @total_pages

    @news_posts = NewsPost.recent_first
                          .with_attached_images
                          .limit(PER_PAGE)
                          .offset((@page - 1) * PER_PAGE)
  end
end
