require "test_helper"
require "minitest/mock"

class ContactsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @contact_params = {
      first_name: "Mario",
      last_name: "Rossi",
      email: "mario.rossi@example.com",
      message: "Vorrei informazioni sui corsi.",
      privacy: "1"
    }
  end

  test "renders the contact page" do
    get contactus_url

    assert_response :success
  end

  test "renders the contact page when GymInfo is missing" do
    GymInfo.delete_all

    get contactus_url

    assert_response :success
  end

  test "sends the contact email and redirects with notice" do
    assert_difference -> { ActionMailer::Base.deliveries.count }, 1 do
      post contactus_create_url, params: @contact_params
    end

    assert_redirected_to contactus_url
    assert_equal "Messaggio inviato con successo! Ti contatteremo presto.", flash[:notice]
  end

  test "logs the error and redirects with alert when delivery fails" do
    logged_errors = []

    ContactMailer.stub(:submission_email, ->(*) { raise "SMTP failure" }) do
      Rails.logger.stub(:error, ->(message) { logged_errors << message }) do
        post contactus_create_url, params: @contact_params
      end
    end

    assert_redirected_to contactus_url
    assert_equal "Errore nell'invio del messaggio. Riprova più tardi.", flash[:alert]
    assert logged_errors.any? { |message| message.include?("SMTP failure") }
  end
end
