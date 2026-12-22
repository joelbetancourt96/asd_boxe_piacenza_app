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

  test "keeps the logo from shrinking when the navigation has many links" do
    get root_url

    assert_select "header a[href='/'] img[class*='shrink-0'][class*='max-w-none']"
    assert_select "header nav[class*='overflow-x-auto']", count: 0
    assert_select "header nav[class*='lg:flex']"
    assert_select "header button[class*='lg:hidden']"
  end

  test "shows the account menu with email and logout on desktop when logged in" do
    sign_in_as users(:two)

    get root_url

    assert_select "details#account-menu[class*='hidden'][class*='lg:block']" do
      assert_select "summary[aria-label='Menu account']"
      assert_select "p", text: users(:two).email
      assert_select "form[action=?]", logout_path do
        assert_select "input[name=_method][value=delete]"
        assert_select "button", text: "Logout"
      end
    end
  end

  test "hides the desktop account menu when not logged in" do
    get root_url

    assert_select "details#account-menu", count: 0
  end
end
