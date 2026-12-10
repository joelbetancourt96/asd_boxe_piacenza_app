require "test_helper"

class BoxersControllerTest < ActionDispatch::IntegrationTest
  test "index json includes visible athlete profiles" do
    get boxers_url(format: :json)

    assert_response :success
    boxers = response.parsed_body["boxers"]
    assert_equal [ profiles(:one).id ], boxers.map { |boxer| boxer["id"] }
  end

  test "index json excludes athlete profiles with isVisible false" do
    profiles(:one).update_columns(isVisible: false)

    get boxers_url(format: :json)

    assert_response :success
    assert_empty response.parsed_body["boxers"]
  end
end
