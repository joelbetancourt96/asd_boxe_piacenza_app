require "test_helper"

class Admin::GymInfosControllerTest < ActionDispatch::IntegrationTest
  test "redirects anonymous users to login on every gym info action" do
    get admin_settings_gym_info_url
    assert_redirected_to login_url

    get admin_edit_settings_gym_info_url
    assert_redirected_to login_url

    patch admin_settings_gym_info_url, params: { gym_info: gym_info_attributes }
    assert_redirected_to login_url
    assert_equal "ASD Boxe Piacenza", gym_infos(:asd_boxe_piacenza).reload.gym_name
  end

  test "redirects non admin users to login on every gym info action" do
    sign_in_as users(:one)

    get admin_settings_gym_info_url
    assert_redirected_to login_url

    get admin_edit_settings_gym_info_url
    assert_redirected_to login_url

    patch admin_settings_gym_info_url, params: { gym_info: gym_info_attributes }
    assert_redirected_to login_url
    assert_equal "ASD Boxe Piacenza", gym_infos(:asd_boxe_piacenza).reload.gym_name
  end

  test "admin renders the gym info summary section" do
    sign_in_as users(:two)

    get admin_settings_gym_info_url

    assert_response :success
    assert_select "p", text: /Modifica indirizzo, contatti e informazioni fiscali/
    assert_select "a[href=?]", admin_edit_settings_gym_info_path, text: "Modifica dati"
    assert_select "dt", text: "Nome della palestra"
    assert_select "dd", text: "ASD Boxe Piacenza"
    assert_select "dt", text: "Partita IVA"
    assert_select "dd", text: "12345678901"
    assert_select "dt", text: "Sede legale"
    assert_select "dd", text: "Via S. Giuseppe 38 29122 Piacenza PC"
    assert_select "dt", text: "Email informazioni"
    assert_select "dd", text: "info.boxepiacenzacr@gmail.com"
    assert_select "dt", text: "Cellulare"
    assert_select "dd", text: "+393384105112"
    assert_select "form", count: 0
  end

  test "admin renders the empty gym info state when the record is missing" do
    GymInfo.delete_all
    sign_in_as users(:two)

    get admin_settings_gym_info_url

    assert_response :success
    assert_select "p", text: "Nessun dato della palestra configurato."
    assert_select "a[href=?]", admin_edit_settings_gym_info_path, count: 0
  end

  test "admin renders the edit form with all gym info values" do
    sign_in_as users(:two)

    get admin_edit_settings_gym_info_url

    assert_response :success
    assert_select "h1", "Modifica i dati della palestra"
    assert_select "form[action=?]", admin_settings_gym_info_path do
      assert_select 'input[name="_method"][value="patch"]'
      assert_select 'input[name="gym_info[gym_name]"][value="ASD Boxe Piacenza"][required][maxlength="100"]'
      assert_select 'input[name="gym_info[gym_address]"][value="Via Fratelli Alberici"][required]'
      assert_select 'input[name="gym_info[gym_subaddress]"][value="Palazzetto dello sport"]'
      assert_select 'input[name="gym_info[zip_code]"][value="29121"][maxlength="10"]'
      assert_select 'input[name="gym_info[city]"][value="Piacenza"][required][maxlength="50"]'
      assert_select 'input[name="gym_info[registered_office_address]"][value="Via S. Giuseppe 38 29122 Piacenza PC"]'
      assert_select 'input[type=email][name="gym_info[info_email]"][value="info.boxepiacenzacr@gmail.com"][required]'
      assert_select 'input[type=tel][name="gym_info[mobile_phone]"][value="+393384105112"]'
      assert_select 'input[name="gym_info[phone]"]'
      assert_select 'input[name="gym_info[vat_number]"][value="12345678901"][required][maxlength="11"]'
      assert_select 'input[name="gym_info[fiscal_code]"][value="1234567910"][maxlength="16"]'
      assert_select "input[type=submit][value=?]", "Salva modifiche"
    end
    assert_select "a[href=?]", admin_settings_path(anchor: "dati-palestra"), text: "Annulla"
  end

  test "admin redirects from edit when the gym info record is missing" do
    GymInfo.delete_all
    sign_in_as users(:two)

    get admin_edit_settings_gym_info_url

    assert_redirected_to admin_settings_url(anchor: "dati-palestra")
    assert_equal "Dati della palestra non trovati.", flash[:alert]
  end

  test "admin updates all gym info fields" do
    sign_in_as users(:two)

    patch admin_settings_gym_info_url, params: { gym_info: gym_info_attributes }

    assert_redirected_to admin_settings_url(anchor: "dati-palestra")
    assert_equal "Dati della palestra aggiornati con successo.", flash[:notice]

    gym_info = gym_infos(:asd_boxe_piacenza).reload
    assert_equal "ASD Boxe Piacenza Aggiornata", gym_info.gym_name
    assert_equal "Via Nuova 1", gym_info.gym_address
    assert_equal "Palestra nuova", gym_info.gym_subaddress
    assert_equal "29010", gym_info.zip_code
    assert_equal "Piacenza", gym_info.city
    assert_equal "Via Legale 2, Piacenza", gym_info.registered_office_address
    assert_equal "0523123456", gym_info.phone
    assert_equal "+393331234567", gym_info.mobile_phone
    assert_equal "nuova.info@boxepiacenza.it", gym_info.info_email
    assert_equal "98765432109", gym_info.vat_number
    assert_equal "98765432101", gym_info.fiscal_code

    get contactus_url
    assert_response :success
    assert_select "p", text: /Via Nuova 1, 29010 Piacenza/
    assert_select "p", text: "+393331234567"
    assert_select "p", text: "nuova.info@boxepiacenza.it"
  end

  test "admin cannot update gym info with invalid data" do
    sign_in_as users(:two)

    patch admin_settings_gym_info_url, params: {
      gym_info: gym_info_attributes.merge(
        gym_name: "",
        info_email: "non-valida",
        zip_code: "12345678901"
      )
    }

    assert_response :unprocessable_entity
    assert_select "h1", "Modifica i dati della palestra"
    assert_select "li", text: /Il nome della palestra non può essere vuoto\./
    assert_select "li", text: /L'email informazioni non è valida\./
    assert_select "li", text: /Il CAP non può superare 10 caratteri\./
    assert_equal "ASD Boxe Piacenza", gym_infos(:asd_boxe_piacenza).reload.gym_name
  end

  test "admin cannot create a new gym info record when it is missing" do
    GymInfo.delete_all
    sign_in_as users(:two)

    assert_no_difference "GymInfo.count" do
      patch admin_settings_gym_info_url, params: { gym_info: gym_info_attributes }
    end

    assert_redirected_to admin_settings_url(anchor: "dati-palestra")
    assert_equal "Dati della palestra non trovati.", flash[:alert]
  end

  private

  def gym_info_attributes
    {
      gym_name: "ASD Boxe Piacenza Aggiornata",
      gym_address: "Via Nuova 1",
      gym_subaddress: "Palestra nuova",
      zip_code: "29010",
      city: "Piacenza",
      registered_office_address: "Via Legale 2, Piacenza",
      phone: "0523123456",
      mobile_phone: "+393331234567",
      info_email: "nuova.info@boxepiacenza.it",
      vat_number: "98765432109",
      fiscal_code: "98765432101"
    }
  end
end
