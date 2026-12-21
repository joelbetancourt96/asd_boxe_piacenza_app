class Admin::BoxersController < Admin::BaseController
  before_action :set_boxer

  def update_visibility
    visible = params[:visible].to_s == "1"

    if @boxer.update(isVisible: visible)
      status = t("flash.boxer_visibility.#{visible ? 'visible' : 'hidden'}")
      redirect_to settings_redirect_path,
                  notice: t("flash.boxer_visibility_updated", name: "#{@boxer.first_name} #{@boxer.last_name}", status: status)
    else
      redirect_to settings_redirect_path,
                  alert: t("flash.boxer_visibility_error")
    end
  end

  def update_record_visibility
    show_record = params[:show_record].to_s == "1"

    if @boxer.update(show_record: show_record)
      status = t("flash.boxer_record_visibility.#{show_record ? 'shown' : 'hidden'}")
      redirect_to settings_redirect_path,
                  notice: t("flash.boxer_record_visibility_updated", name: "#{@boxer.first_name} #{@boxer.last_name}", status: status)
    else
      redirect_to settings_redirect_path,
                  alert: t("flash.boxer_record_visibility_error")
    end
  end

  def destroy
    boxer_name = "#{@boxer.first_name} #{@boxer.last_name}"
    user = @boxer.user

    ActiveRecord::Base.transaction do
      @boxer.enrollments.destroy_all
      @boxer.destroy!
      user&.destroy!
    end

    redirect_to settings_redirect_path,
                notice: t("flash.boxer_destroyed", name: boxer_name)
  rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::InvalidForeignKey
    redirect_to settings_redirect_path,
                alert: t("flash.boxer_destroy_error")
  end

  private

  def set_boxer
    @boxer = Profile.where(profile_type: :atleta_agonista).find(params[:id])
  end

  def settings_redirect_path
    state = {}
    state[:q] = params[:q].to_s.strip if params[:q].present?
    state[:sort] = params[:sort] if Admin::SettingsController::SORT_COLUMNS.include?(params[:sort])
    state[:direction] = params[:direction] if Admin::SettingsController::SORT_DIRECTIONS.include?(params[:direction])
    state[:page] = params[:page].to_i if params[:page].to_i > 1

    admin_settings_path(**state, anchor: "pugili")
  end
end
