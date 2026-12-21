require "test_helper"

class Admin::BoxersControllerTest < ActionDispatch::IntegrationTest
  test "redirects anonymous users to login" do
    patch admin_boxer_visibility_url(profiles(:one)), params: { visible: "0" }

    assert_redirected_to login_url
    assert profiles(:one).reload.isVisible
  end

  test "redirects non admin users to login" do
    sign_in_as users(:one)

    patch admin_boxer_visibility_url(profiles(:one)), params: { visible: "0" }

    assert_redirected_to login_url
    assert profiles(:one).reload.isVisible
  end

  test "admin hides and shows a boxer inline" do
    sign_in_as users(:two)

    patch admin_boxer_visibility_url(profiles(:one)), params: { visible: "0" }

    assert_response :redirect
    assert_equal admin_settings_url(anchor: "pugili"), response.location
    assert_not profiles(:one).reload.isVisible

    patch admin_boxer_visibility_url(profiles(:one)), params: { visible: "1" }

    assert_response :redirect
    assert profiles(:one).reload.isVisible
  end

  test "admin cannot toggle visibility of non athlete profiles" do
    sign_in_as users(:two)

    patch admin_boxer_visibility_url(profiles(:two)), params: { visible: "0" }

    assert_response :not_found
    assert profiles(:two).reload.isVisible
  end

  test "admin toggle preserves list state in redirect" do
    sign_in_as users(:two)

    patch admin_boxer_visibility_url(profiles(:one), q: "rossi", sort: "first_name", direction: "desc", page: "2"),
          params: { visible: "0" }

    assert_response :redirect
    assert_equal admin_settings_url(q: "rossi", sort: "first_name", direction: "desc", page: 2, anchor: "pugili"), response.location
    assert_not profiles(:one).reload.isVisible
  end

  test "redirects anonymous users to login on record visibility toggle" do
    patch admin_boxer_record_visibility_url(profiles(:one)), params: { show_record: "1" }

    assert_redirected_to login_url
    assert_not profiles(:one).reload.show_record
  end

  test "redirects non admin users to login on record visibility toggle" do
    sign_in_as users(:one)

    patch admin_boxer_record_visibility_url(profiles(:one)), params: { show_record: "1" }

    assert_redirected_to login_url
    assert_not profiles(:one).reload.show_record
  end

  test "admin shows and hides the boxer record inline without changing visibility" do
    sign_in_as users(:two)

    patch admin_boxer_record_visibility_url(profiles(:one)), params: { show_record: "1" }

    assert_response :redirect
    assert_equal admin_settings_url(anchor: "pugili"), response.location
    profiles(:one).reload
    assert profiles(:one).show_record
    assert profiles(:one).isVisible

    patch admin_boxer_record_visibility_url(profiles(:one)), params: { show_record: "0" }

    assert_response :redirect
    profiles(:one).reload
    assert_not profiles(:one).show_record
    assert profiles(:one).isVisible
  end

  test "admin cannot toggle record visibility of non athlete profiles" do
    sign_in_as users(:two)

    patch admin_boxer_record_visibility_url(profiles(:two)), params: { show_record: "0" }

    assert_response :not_found
    assert profiles(:two).reload.show_record
  end

  test "admin record toggle preserves list state in redirect" do
    sign_in_as users(:two)

    patch admin_boxer_record_visibility_url(profiles(:one), q: "rossi", sort: "first_name", direction: "desc", page: "2"),
          params: { show_record: "1" }

    assert_response :redirect
    assert_equal admin_settings_url(q: "rossi", sort: "first_name", direction: "desc", page: 2, anchor: "pugili"), response.location
    assert profiles(:one).reload.show_record
  end

  test "redirects anonymous users to login on destroy" do
    assert_no_difference [ "Profile.count", "AthleteDetail.count", "User.count", "Enrollment.count" ] do
      delete admin_boxer_url(profiles(:one))
    end

    assert_redirected_to login_url
  end

  test "redirects non admin users to login on destroy" do
    sign_in_as users(:one)

    assert_no_difference [ "Profile.count", "AthleteDetail.count", "User.count", "Enrollment.count" ] do
      delete admin_boxer_url(profiles(:one))
    end

    assert_redirected_to login_url
  end

  test "admin destroys boxer with athlete detail, enrollments and user" do
    boxer = profiles(:one)
    athlete_detail = athlete_details(:one)
    user = users(:one)
    sign_in_as users(:two)

    assert_difference -> { Profile.count } => -1,
                      -> { AthleteDetail.count } => -1,
                      -> { Enrollment.count } => -1,
                      -> { User.count } => -1 do
      delete admin_boxer_url(boxer)
    end

    assert_response :redirect
    assert_equal admin_settings_url(anchor: "pugili"), response.location
    assert_not Profile.exists?(boxer.id)
    assert_not AthleteDetail.exists?(athlete_detail.id)
    assert_not User.exists?(user.id)
  end

  test "admin destroys boxer without linked user" do
    boxer = Profile.create!(first_name: "Luca", last_name: "Bianchi", profile_type: :atleta_agonista)
    sign_in_as users(:two)

    assert_difference -> { Profile.count } => -1, -> { User.count } => 0 do
      delete admin_boxer_url(boxer)
    end

    assert_response :redirect
    assert_not Profile.exists?(boxer.id)
  end

  test "admin cannot destroy non athlete profiles" do
    sign_in_as users(:two)

    assert_no_difference [ "Profile.count", "User.count" ] do
      delete admin_boxer_url(profiles(:two))
    end

    assert_response :not_found
    assert Profile.exists?(profiles(:two).id)
  end

  test "admin destroy preserves list state in redirect" do
    boxer = Profile.create!(first_name: "Luca", last_name: "Bianchi", profile_type: :atleta_agonista)
    sign_in_as users(:two)

    delete admin_boxer_url(boxer, q: "bianchi", sort: "first_name", direction: "desc", page: "2")

    assert_response :redirect
    assert_equal admin_settings_url(q: "bianchi", sort: "first_name", direction: "desc", page: 2, anchor: "pugili"), response.location
    assert_not Profile.exists?(boxer.id)
  end
end
