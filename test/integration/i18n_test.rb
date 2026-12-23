require "test_helper"

class I18nTest < ActionDispatch::IntegrationTest
  test "public pages render without missing translations in italian and english" do
    public_paths = [
      root_url,
      aboutus_url,
      courses_url,
      news_url,
      contactus_url,
      boxers_url,
      login_url,
      signup_url,
      privacy_policy_url,
      cookie_policy_url
    ]

    %i[it en].each do |locale|
      I18n.with_locale(locale) do
        public_paths.each do |path|
          get path

          assert_response :success
          assert_no_match(/translation missing/i, response.body, "#{locale} #{path}")
        end
      end
    end
  end

  test "public pages display english copy when locale is english" do
    I18n.with_locale(:en) do
      get root_url
      assert_select "h1", "Boxe Piacenza"
      assert_select "p", text: /Discover courses dedicated/
      assert_select "a", text: "Discover courses"

      get aboutus_url
      assert_select "h2", "ABOUT US"
      assert_select "p", text: /For over 50 years, Boxe Piacenza/

      get courses_url
      assert_select "h2", "CHOOSE THE COURSE THAT SUITS YOUR NEEDS"
      assert_select "span", text: "MON"
      assert_select "p", text: /Constantly supervised by our federal coaches/

      get news_url
      assert_select "h1", "NEWS"
      assert_select "p", text: /The latest events, matches and achievements of the gym\./
      assert_select "article h2", text: "Vittoria in casa"

      get contactus_url
      assert_select "h2", "CONTACT US"
      assert_select "input[placeholder=?]", "Your first name"
      assert_select "textarea[placeholder=?]", "Your message..."
      assert_select "input[type=submit][value=?]", "Send Message"

      get boxers_url
      assert_select "h2", "OUR BOXERS"
      assert_includes response.body, "Search boxer by first or last name..."
      assert_includes response.body, "No boxers found"

      get login_url
      assert_select "h1", "Welcome back"
      assert_select "a", text: "Sign up"

      get signup_url
      assert_select "h2", "Create your account"
      assert_select "option", text: "Competitive athlete"

      get privacy_policy_url
      assert_select "h1", "PRIVACY POLICY"
      assert_select "h2", "1. Data Controller"
      assert_select "h2", "5. Rights of the Data Subject"

      get cookie_policy_url
      assert_select "h1", "COOKIE POLICY"
      assert_select "h2", "2. Cookies Used by This Website"
    end
  end

  test "admin pages render without missing translations in italian and english" do
    sign_in_as users(:two)

    %i[it en].each do |locale|
      I18n.with_locale(locale) do
        get admin_settings_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} admin settings")

        get admin_settings_courses_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} admin courses section")

        get admin_settings_gym_info_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} admin gym info section")

        get admin_settings_news_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} admin news section")

        get new_admin_news_post_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} new news")

        get edit_admin_news_post_url(news_posts(:match_home))
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} edit news")

        get admin_edit_settings_gym_info_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} edit gym info")

        get new_admin_course_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} new course")

        get edit_admin_course_url(courses(:agonisti))
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} edit course")

        get new_boxer_url
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} new boxer")

        get edit_boxer_url(profiles(:one))
        assert_response :success
        assert_no_match(/translation missing/i, response.body, "#{locale} edit boxer")
      end
    end
  end

  test "admin settings displays english copy when locale is english" do
    sign_in_as users(:two)

    I18n.with_locale(:en) do
      get admin_settings_url

      assert_select "h1", "Settings"
      assert_select "h2", "Boxers"
      assert_select "h2", "Courses"
      assert_select "h2", "Gym details"
      assert_select "h2", "News"
      assert_select "input[type=submit][value=?]", "Search"
      assert_select "th", text: /Last name/
      assert_select "th", text: /Weight \(kg\)/
      assert_select "button", text: "Delete"

      get admin_settings_courses_url
      assert_select "th", text: "Name"
      assert_select "th", text: "Start"
      assert_select "th", text: "End"
      assert_select "th", text: "Days"
      assert_select "a", text: "Go to courses"
      assert_select "a", text: "New course"

      get admin_settings_news_url
      assert_select "th", text: "Date"
      assert_select "th", text: "Title"
      assert_select "th", text: "Photos"
      assert_select "th", text: "Actions"
      assert_select "a", text: "Go to News"
      assert_select "a", text: "New news"
      assert_select "td", text: "Vittoria in casa"

      get admin_settings_gym_info_url
      assert_select "a", text: "Edit details"
      assert_select "dt", text: "Gym name"
      assert_select "dt", text: "VAT number"
      assert_select "h3", text: "Contacts"

      get admin_edit_settings_gym_info_url
      assert_select "h1", "Edit gym details"
      assert_select "label", text: "Gym name"
      assert_select "label", text: "Information email"
      assert_select "input[type=submit][value=?]", "Save changes"

      get new_admin_course_url
      assert_select "h1", "Create a new course"
      assert_select "p", text: "Training days"
      assert_select "input[type=submit][value=?]", "Create course"

      get new_admin_news_post_url
      assert_select "h1", "Create a new news"
      assert_select "label", text: "Title"
      assert_select "label", text: "Event date"
      assert_select "label", text: "Description"
      assert_select "p", text: "Photos"
      assert_select "label", text: "Add photos"
      assert_select "input[type=submit][value=?]", "Create news"

      get edit_admin_news_post_url(news_posts(:match_home))
      assert_select "h1", "Edit the news"
      assert_select "input[type=submit][value=?]", "Save changes"
    end
  end

  test "flash messages and validation errors are translated in english" do
    I18n.with_locale(:en) do
      post login_url, params: { email: "unknown@example.com", password: "password123" }
      assert_equal "Invalid email or password.", flash[:alert]

      post signup_url, params: {
        user: {
          email: "",
          password: "123",
          password_confirmation: "456",
          profile_attributes: { first_name: "", last_name: "", profile_type: "" }
        }
      }

      assert_response :unprocessable_entity
      assert_no_match(/translation missing/i, response.body)
      assert_includes response.body, "Email can&#39;t be blank."
      assert_includes response.body, "Password is too short"
      assert_includes response.body, "Password and confirmation don&#39;t match."
    end
  end
end
