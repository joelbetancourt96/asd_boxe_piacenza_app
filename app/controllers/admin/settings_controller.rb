class Admin::SettingsController < Admin::BaseController
  PER_PAGE = 10
  SORT_COLUMNS = %w[last_name first_name].freeze
  SORT_DIRECTIONS = %w[asc desc].freeze

  def show
    @search_query = params[:q].to_s.strip
    @sort_column = SORT_COLUMNS.include?(params[:sort]) ? params[:sort] : "last_name"
    @sort_direction = SORT_DIRECTIONS.include?(params[:direction]) ? params[:direction] : "asc"

    scope = filtered_boxers(@search_query)
    @total_count = scope.count
    @total_pages = [ (@total_count / PER_PAGE.to_f).ceil, 1 ].max
    @page = params[:page].to_i
    @page = 1 if @page < 1
    @page = @total_pages if @page > @total_pages

    @boxers = ordered_boxers(scope)
              .includes(:athlete_detail)
              .limit(PER_PAGE)
              .offset((@page - 1) * PER_PAGE)
  end

  def courses
    @courses = Course.order(:start_time, :name).load
    render partial: "admin/settings/courses_section"
  end

  def news
    @news_posts = NewsPost.recent_first.with_attached_images
    render partial: "admin/settings/news_section"
  end

  private

  def filtered_boxers(query)
    scope = Profile.where(profile_type: :atleta_agonista)

    query.split.each do |term|
      pattern = "%#{Profile.sanitize_sql_like(term)}%"
      scope = scope.where("profiles.first_name ILIKE :pattern OR profiles.last_name ILIKE :pattern", pattern: pattern)
    end

    scope
  end

  def ordered_boxers(scope)
    secondary_column = @sort_column == "last_name" ? "first_name" : "last_name"

    scope.order(@sort_column => @sort_direction, secondary_column => :asc, id: :asc)
  end
end
