require "test_helper"

class CoursesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get courses_url
    assert_response :success
  end

  test "renders cards for courses without any weekday enabled" do
    course = Course.create!(
      name: "Corso Senza Giorni",
      start_time: "10:00",
      end_time: "11:00"
    )

    get courses_url

    assert_response :success
    assert_select "h3", text: course.name
    assert_select "article", text: /Corso Senza Giorni/
  end
end
