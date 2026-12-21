require "test_helper"

class CourseTest < ActiveSupport::TestCase
  test "is valid without any weekday enabled" do
    course = Course.new(name: "Corso Senza Giorni", start_time: "10:00", end_time: "11:00")

    assert course.valid?
  end

  test "requires end time after start time" do
    course = Course.new(name: "Corso Invalido", start_time: "11:00", end_time: "10:00")

    assert_not course.valid?
    assert_includes course.errors[:end_time], "deve essere successivo all'orario di inizio"
  end
end
