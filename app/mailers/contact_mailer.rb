class ContactMailer < ApplicationMailer
  default from: "ASD Boxe Piacenza <r.joelbetancourt96@gmail.com>"

  def submission_email(contact_params)
    @name = contact_params[:first_name]
    @lastname = contact_params[:last_name]
    @email = contact_params[:email]
    @message = contact_params[:message]

    mail(
      to: "info.boxepiacenzacr@gmail.com",
      reply_to: @email,
      subject: I18n.t("contact_mailer.subject", name: @name, lastname: @lastname)
    )
  end
end
