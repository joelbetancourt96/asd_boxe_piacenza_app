class Admin::BoxersController < Admin::BaseController
  before_action :set_boxer

  def update_visibility
    visible = params[:visible].to_s == "1"

    if @boxer.update(isVisible: visible)
      redirect_to admin_settings_path(anchor: "pugili"),
                  notice: "#{@boxer.first_name} #{@boxer.last_name} è ora #{visible ? 'visibile' : 'nascosto'} nella pagina Pugili."
    else
      redirect_to admin_settings_path(anchor: "pugili"),
                  alert: "Impossibile aggiornare la visibilità del pugile."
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

    redirect_to admin_settings_path(anchor: "pugili"),
                notice: "#{boxer_name} è stato eliminato definitivamente."
  rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::InvalidForeignKey
    redirect_to admin_settings_path(anchor: "pugili"),
                alert: "Impossibile eliminare il pugile."
  end

  private

  def set_boxer
    @boxer = Profile.where(profile_type: :atleta_agonista).find(params[:id])
  end
end
