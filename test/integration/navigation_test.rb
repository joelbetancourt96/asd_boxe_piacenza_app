require "test_helper"

class NavigationTest < ActionDispatch::IntegrationTest
  test "shows the settings link to admins" do
    sign_in_as users(:two)

    get root_url

    assert_select "a[href=?]", admin_settings_path
  end

  test "hides the settings link from non admin users" do
    sign_in_as users(:one)

    get root_url

    assert_select "a[href=?]", admin_settings_path, count: 0
  end

  test "hides the settings link from anonymous users" do
    get root_url

    assert_select "a[href=?]", admin_settings_path, count: 0
  end
end
