class Admin::NewsPostsController < Admin::BaseController
  before_action :set_news_post, only: [ :edit, :update, :destroy ]

  def new
    @news_post = NewsPost.new
  end

  def create
    attributes = news_post_params
    attributes.delete(:remove_image_ids)
    images = attributes.delete(:images)
    @news_post = NewsPost.new(attributes)
    @news_post.images.attach(images) if images.present?

    if @news_post.save
      redirect_to admin_settings_path(anchor: "notizie"), notice: t("flash.news_post_created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    attributes = news_post_params
    remove_ids = attributes.delete(:remove_image_ids)
    images = attributes.delete(:images)
    @news_post.assign_attributes(attributes)
    @news_post.removed_image_ids = remove_ids
    @news_post.images.attach(images) if images.present?

    if @news_post.save
      purge_selected_images(remove_ids)
      @news_post.removed_image_ids = []
      redirect_to admin_settings_path(anchor: "notizie"), notice: t("flash.news_post_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @news_post.title
    @news_post.images.each(&:purge)
    @news_post.destroy!
    redirect_to admin_settings_path(anchor: "notizie"), notice: t("flash.news_post_destroyed", title: title)
  rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::InvalidForeignKey
    redirect_to admin_settings_path(anchor: "notizie"), alert: t("flash.news_post_destroy_error")
  end

  private

  def set_news_post
    @news_post = NewsPost.find(params[:id])
  end

  def news_post_params
    params.require(:news_post).permit(
      :title,
      :event_date,
      :description,
      :is_visible,
      images: [],
      remove_image_ids: []
    )
  end

  def purge_selected_images(ids)
    return if ids.blank?

    ActiveStorage::Attachment.where(record: @news_post, name: "images", id: ids).find_each(&:purge)
  end
end
