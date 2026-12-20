class ContactsController < ApplicationController
  def index
  end

  def create
    @contact_params = contact_params
    ContactMailer.submission_email(@contact_params).deliver_now
    redirect_to contactus_path, notice: t("flash.contact_success")
  rescue StandardError => e
    Rails.logger.error("[ContactsController#create] #{e.class}: #{e.message}\n#{e.backtrace&.join("\n")}")
    redirect_to contactus_path, alert: t("flash.contact_error")
  end

  private

  def contact_params
    params.permit(:first_name, :last_name, :email, :message, :privacy)
  end
end
