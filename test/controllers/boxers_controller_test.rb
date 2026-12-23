require "test_helper"

class BoxersControllerTest < ActionDispatch::IntegrationTest
  test "index json includes visible athlete profiles" do
    get boxers_url(format: :json)

    assert_response :success
    boxers = response.parsed_body["boxers"]
    assert_equal [ profiles(:one).id ], boxers.map { |boxer| boxer["id"] }
    assert_equal false, boxers.first["show_record"]
  end

  test "index json exposes the show_record flag" do
    profiles(:one).update_columns(show_record: true)

    get boxers_url(format: :json)

    assert_response :success
    assert_equal true, response.parsed_body["boxers"].first["show_record"]
  end

  test "index json excludes athlete profiles with isVisible false" do
    profiles(:one).update_columns(isVisible: false)

    get boxers_url(format: :json)

    assert_response :success
    assert_empty response.parsed_body["boxers"]
  end

  test "index html does not expose edit links" do
    sign_in_as users(:two)

    get boxers_url

    assert_response :success
    assert_not_includes response.body, "edit_path"
  end

  test "new redirects anonymous users to login" do
    get new_boxer_url

    assert_redirected_to login_url
  end

  test "new redirects non admin users to login" do
    sign_in_as users(:one)

    get new_boxer_url

    assert_redirected_to login_url
  end

  test "new renders the form for admins without account or profile type fields" do
    sign_in_as users(:two)

    get new_boxer_url

    assert_response :success
    assert_select "form[action=?]", boxers_path
    assert_not_includes response.body, "profile[profile_type]"
    assert_not_includes response.body, "user[email]"
  end

  test "admin new form marks required fields for browser validation" do
    sign_in_as users(:two)

    get new_boxer_url

    assert_response :success
    %w[profile[first_name] profile[last_name]].each do |name|
      assert_select "input[name=?][required]", name
    end
    %w[fpi_card_id category wins draws losses weight].each do |field|
      assert_select "input[name=?][required]", "profile[athlete_detail_attributes][#{field}]"
    end
    assert_select 'input[name="profile[athlete_detail_attributes][weight]"][min="0.1"]'
    assert_select 'input[type=checkbox][name="profile[isVisible]"][checked]'
    assert_select 'input[type=checkbox][name="profile[show_record]"]'
    assert_select 'input[type=checkbox][name="profile[show_record]"][checked]', count: 0
  end

  test "admin creates a boxer with hidden profile and visible record flags" do
    sign_in_as users(:two)
    params = valid_boxer_params
    params[:profile][:isVisible] = "0"
    params[:profile][:show_record] = "1"

    post boxers_url, params: params

    assert_redirected_to boxers_url
    boxer = Profile.order(:id).last
    assert_not boxer.isVisible
    assert boxer.show_record
  end

  test "admin creates a visible athlete profile without user or athlete detail defaults" do
    sign_in_as users(:two)

    assert_difference [ "Profile.count", "AthleteDetail.count" ], 1 do
      assert_no_difference "User.count" do
        post boxers_url, params: valid_boxer_params
      end
    end

    assert_redirected_to boxers_url
    assert_equal "Pugile creato con successo.", flash[:notice]

    boxer = Profile.order(:id).last
    assert_nil boxer.user_id
    assert_equal "atleta_agonista", boxer.profile_type
    assert_equal true, boxer.isVisible
    assert_equal "TESS999", boxer.athlete_detail.fpi_card_id
    assert_equal "Pesi Leggeri", boxer.athlete_detail.category
    assert_equal 2, boxer.athlete_detail.wins
    assert_equal 1, boxer.athlete_detail.draws
    assert_equal 0, boxer.athlete_detail.losses
    assert_equal 61.5, boxer.athlete_detail.weight.to_f
    assert_equal "Il Lampo", boxer.athlete_detail.nickname

    get boxers_url(format: :json)
    assert_includes response.parsed_body["boxers"].map { |item| item["id"] }, boxer.id
  end

  test "admin cannot create non athlete profiles from the boxer form" do
    sign_in_as users(:two)
    params = valid_boxer_params
    params[:profile][:profile_type] = "admin"

    post boxers_url, params: params

    assert_redirected_to boxers_url
    assert_equal "atleta_agonista", Profile.order(:id).last.profile_type
  end

  test "admin create renders errors for invalid data" do
    sign_in_as users(:two)
    params = valid_boxer_params
    params[:profile][:first_name] = ""
    params[:profile][:athlete_detail_attributes][:fpi_card_id] = athlete_details(:one).fpi_card_id

    assert_no_difference [ "Profile.count", "AthleteDetail.count" ] do
      post boxers_url, params: params
    end

    assert_response :unprocessable_entity
  end

  test "admin create with blank athlete detail shows translated errors" do
    sign_in_as users(:two)

    assert_no_difference [ "Profile.count", "AthleteDetail.count" ] do
      post boxers_url, params: {
        profile: {
          first_name: "Luca",
          last_name: "Bianchi",
          athlete_detail_attributes: {
            fpi_card_id: "",
            category: "",
            weight: ""
          }
        }
      }
    end

    assert_response :unprocessable_entity
    assert_includes response.body, "FPI Card ID non può essere vuoto"
    assert_includes response.body, "Peso deve essere un numero"
    assert_includes response.body, "Categoria non può essere vuoto"
  end

  test "non admin cannot create boxers" do
    sign_in_as users(:one)

    assert_no_difference [ "Profile.count", "AthleteDetail.count", "User.count" ] do
      post boxers_url, params: valid_boxer_params
    end

    assert_redirected_to login_url
  end

  test "admin create with invalid data and uploaded photo re-renders the form" do
    sign_in_as users(:two)
    params = valid_boxer_params
    params[:profile][:athlete_detail_attributes][:fpi_card_id] = athlete_details(:one).fpi_card_id
    params[:profile][:profile_image] = uploaded_photo

    assert_no_difference [ "Profile.count", "AthleteDetail.count" ] do
      post boxers_url, params: params
    end

    assert_response :unprocessable_entity
    assert_includes response.body, "La foto «Lomachenko.jpg» non è stata salvata"
    assert_select 'img[src*="active_storage"]', count: 0
  end

  test "admin update with invalid data and new uploaded photo re-renders the form" do
    sign_in_as users(:two)

    patch boxer_url(profiles(:one)), params: {
      profile: { first_name: "", profile_image: uploaded_photo }
    }

    assert_response :unprocessable_entity
    assert_includes response.body, "La foto «Lomachenko.jpg» non è stata salvata"
    assert_select 'img[src*="active_storage"]', count: 0
  end

  test "admin edit form manages visibility flags without the profile type selector" do
    sign_in_as users(:two)

    get edit_boxer_url(profiles(:one))

    assert_response :success
    assert_not_includes response.body, "profile[profile_type]"
    assert_select 'input[type=checkbox][name="profile[isVisible]"][checked]'
    assert_select 'input[type=checkbox][name="profile[show_record]"]'
    assert_select 'input[type=checkbox][name="profile[show_record]"][checked]', count: 0
  end

  test "admin cannot change the profile type from the boxer form" do
    sign_in_as users(:two)

    patch boxer_url(profiles(:one)), params: {
      profile: { profile_type: "admin", isVisible: "0", show_record: "1" }
    }

    assert_redirected_to boxers_url
    profiles(:one).reload
    assert_equal "atleta_agonista", profiles(:one).profile_type
    assert_not profiles(:one).isVisible
    assert profiles(:one).show_record
  end

  private

  def uploaded_photo
    Rack::Test::UploadedFile.new(
      StringIO.new("\xFF\xD8\xFF\xD9".b),
      "image/jpeg",
      true,
      original_filename: "Lomachenko.jpg"
    )
  end

  def valid_boxer_params
    {
      profile: {
        first_name: "Luca",
        last_name: "Bianchi",
        athlete_detail_attributes: {
          fpi_card_id: "TESS999",
          category: "Pesi Leggeri",
          wins: 2,
          draws: 1,
          losses: 0,
          weight: 61.5,
          nickname: "Il Lampo",
          is_pro: "0"
        }
      }
    }
  end
end
