class Admin::CoursesController < Admin::BaseController
  before_action :set_course, only: [ :edit, :update, :destroy ]

  def new
    @course = Course.new
  end

  def create
    @course = Course.new(course_params)

    if @course.save
      redirect_to admin_settings_path(anchor: "corsi"), notice: t("flash.course_created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @course.update(course_params)
      redirect_to admin_settings_path(anchor: "corsi"), notice: t("flash.course_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @course.enrollments.exists?
      redirect_to admin_settings_path(anchor: "corsi"), alert: t("flash.course_has_enrollments")
    else
      @course.destroy!
      redirect_to admin_settings_path(anchor: "corsi"), notice: t("flash.course_destroyed", name: @course.name)
    end
  rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::InvalidForeignKey
    redirect_to admin_settings_path(anchor: "corsi"), alert: t("flash.course_destroy_error")
  end

  private

  def set_course
    @course = Course.find(params[:id])
  end

  def course_params
    params.require(:course).permit(
      :name,
      :start_time,
      :end_time,
      :description,
      :monday,
      :tuesday,
      :wednesday,
      :thursday,
      :friday
    )
  end
end
