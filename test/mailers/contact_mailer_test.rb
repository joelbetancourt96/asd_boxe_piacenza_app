require "test_helper"

class ContactMailerTest < ActionMailer::TestCase
  test "submission_email" do
    contact_params = {
      first_name: "John",
      last_name: "Doe",
      email: "john@example.com",
      message: "Test message"
    }

    mail = ContactMailer.submission_email(contact_params)
    assert_equal "Nuovo messaggio di contatto da John Doe", mail.subject
    assert_equal [ "r.joelbetancourt96@gmail.com" ], mail.from
    assert_equal [ "info.boxepiacenzacr@gmail.com" ], mail.to
    assert_equal [ "john@example.com" ], mail.reply_to
    assert_match "John", mail.body.encoded
    assert_match "Test message", mail.body.encoded
  end

  test "submission_email follows the information email in gym info" do
    contact_params = {
      first_name: "John",
      last_name: "Doe",
      email: "john@example.com",
      message: "Test message"
    }
    gym_infos(:asd_boxe_piacenza).update!(info_email: "nuova.info@boxepiacenza.it")

    mail = ContactMailer.submission_email(contact_params)

    assert_equal [ "nuova.info@boxepiacenza.it" ], mail.to
  end

  test "submission_email in english" do
    contact_params = {
      first_name: "John",
      last_name: "Doe",
      email: "john@example.com",
      message: "Test message"
    }

    I18n.with_locale(:en) do
      mail = ContactMailer.submission_email(contact_params)

      assert_equal "New contact message from John Doe", mail.subject
      assert_match "New Contact Message", mail.body.encoded
      assert_match "From ASD Boxe Piacenza", mail.body.encoded
      assert_match "This is an automated message", mail.body.encoded
    end
  end
end
