class Admin::GymInfosController < Admin::BaseController
  before_action :set_gym_info, only: [ :edit, :update ]

  def show
    @gym_info = GymInfo.first
    render partial: "admin/settings/gym_info_section"
  end

  def edit
  end

  def update
    if @gym_info.update(gym_info_params)
      redirect_to admin_settings_path(anchor: "dati-palestra"), notice: t("flash.gym_info_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_gym_info
    @gym_info = GymInfo.first

    return if @gym_info

    redirect_to admin_settings_path(anchor: "dati-palestra"), alert: t("flash.gym_info_missing")
  end

  def gym_info_params
    params.require(:gym_info).permit(
      :gym_name,
      :gym_address,
      :gym_subaddress,
      :zip_code,
      :city,
      :registered_office_address,
      :phone,
      :mobile_phone,
      :info_email,
      :vat_number,
      :fiscal_code
    )
  end
end
