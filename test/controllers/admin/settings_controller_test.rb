require "test_helper"

class Admin::SettingsControllerTest < ActionDispatch::IntegrationTest
  test "redirects anonymous users to login" do
    get admin_settings_url

    assert_redirected_to login_url
  end

  test "redirects non admin users to login" do
    sign_in_as users(:one)

    get admin_settings_url

    assert_redirected_to login_url
  end

  test "renders the settings dashboard for admins" do
    sign_in_as users(:two)

    get admin_settings_url

    assert_response :success
    assert_select "h1", /Impostazioni/
    assert_select "a[href=?]", boxers_path
    assert_select "a[href=?]", new_boxer_path
    assert_select "a[href=?]", edit_boxer_path(profiles(:one))
    assert_select "h2", text: "Pugili"
    assert_select "h2", text: "Corsi"
    assert_select "h2", text: "Dati palestra"
  end

  test "shows the boxers table with inline visibility toggle" do
    sign_in_as users(:two)

    get admin_settings_url

    assert_select "table"
    assert_select "th", text: "Nome e cognome"
    assert_select "th", text: "Nickname"
    assert_select "th", text: "Peso"
    assert_select "th", text: "FPI Card"
    assert_select "th", text: "Visibile"
    assert_select "td", text: /Rossi Mario/
    assert_select "td", text: "Il Toro"
    assert_select "td", text: /75\.5 kg/
    assert_select "td", text: "TESS001"
    assert_select "form[action=?]", admin_boxer_visibility_path(profiles(:one)) do
      assert_select "input[type=checkbox][name=visible][checked]"
    end
    assert_select "form[action=?]", admin_boxer_path(profiles(:one)) do
      assert_select "input[name=_method][value=delete]"
      assert_select "button", text: "Elimina"
    end
  end

  test "admin root renders the settings dashboard" do
    sign_in_as users(:two)

    get admin_root_url

    assert_response :success
    assert_select "h1", /Impostazioni/
  end
end
