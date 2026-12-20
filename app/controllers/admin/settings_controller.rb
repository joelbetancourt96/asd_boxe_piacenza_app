class Admin::SettingsController < Admin::BaseController
  def show
    @boxers = Profile.where(profile_type: :atleta_agonista)
                     .order(:last_name, :first_name)
                     .includes(:athlete_detail)
  end
end
