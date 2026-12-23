require "test_helper"

class Admin::CoursesControllerTest < ActionDispatch::IntegrationTest
  test "redirects anonymous users to login on every course action" do
    get new_admin_course_url
    assert_redirected_to login_url

    assert_no_difference "Course.count" do
      post admin_courses_url, params: { course: course_attributes }
    end
    assert_redirected_to login_url

    get edit_admin_course_url(courses(:agonisti))
    assert_redirected_to login_url

    patch admin_course_url(courses(:agonisti)), params: { course: { name: "Hacked" } }
    assert_redirected_to login_url
    assert_not_equal "Hacked", courses(:agonisti).reload.name

    assert_no_difference "Course.count" do
      delete admin_course_url(courses(:afternoon_amateurs))
    end
    assert_redirected_to login_url
  end

  test "redirects non admin users to login on every course action" do
    sign_in_as users(:one)

    get new_admin_course_url
    assert_redirected_to login_url

    assert_no_difference "Course.count" do
      post admin_courses_url, params: { course: course_attributes }
    end
    assert_redirected_to login_url

    get edit_admin_course_url(courses(:agonisti))
    assert_redirected_to login_url

    patch admin_course_url(courses(:agonisti)), params: { course: { name: "Hacked" } }
    assert_redirected_to login_url
    assert_not_equal "Hacked", courses(:agonisti).reload.name

    assert_no_difference "Course.count" do
      delete admin_course_url(courses(:afternoon_amateurs))
    end
    assert_redirected_to login_url
  end

  test "admin renders the new course form with schedule, weekdays and description fields" do
    sign_in_as users(:two)

    get new_admin_course_url

    assert_response :success
    assert_select "h1", "Crea un nuovo corso"
    assert_select "form[action=?][method=post]", admin_courses_path do
      assert_select 'input[name="course[name]"]'
      assert_select 'input[type=time][name="course[start_time]"]'
      assert_select 'input[type=time][name="course[end_time]"]'
      assert_select 'textarea[name="course[description]"]'
      %w[monday tuesday wednesday thursday friday].each do |day|
        assert_select "input[type=checkbox][name=?]", "course[#{day}]"
      end
      assert_select 'input[type=submit][value="Crea corso"]'
    end
    assert_select "a[href=?]", admin_settings_path(anchor: "corsi"), text: "Annulla"
  end

  test "admin creates a course with schedule, description and weekdays" do
    sign_in_as users(:two)

    assert_difference "Course.count", 1 do
      post admin_courses_url, params: { course: course_attributes }
    end

    assert_redirected_to admin_settings_url(anchor: "corsi")
    assert_equal "Corso creato con successo.", flash[:notice]

    course = Course.order(:id).last
    assert_equal "Corso Nuovo", course.name
    assert_equal "09:00", course.start_time.strftime("%H:%M")
    assert_equal "10:30", course.end_time.strftime("%H:%M")
    assert_equal "Descrizione del nuovo corso", course.description
    assert course.monday
    assert_not course.tuesday
    assert course.wednesday
    assert_not course.thursday
    assert course.friday
  end

  test "admin creates a course without any weekday enabled" do
    sign_in_as users(:two)

    assert_difference "Course.count", 1 do
      post admin_courses_url, params: {
        course: {
          name: "Corso Senza Giorni",
          start_time: "11:00",
          end_time: "12:00",
          description: "Corso senza giorni"
        }
      }
    end

    assert_redirected_to admin_settings_url(anchor: "corsi")
    course = Course.order(:id).last
    assert_not course.monday
    assert_not course.tuesday
    assert_not course.wednesday
    assert_not course.thursday
    assert_not course.friday
  end

  test "admin cannot create a course with invalid data" do
    sign_in_as users(:two)

    assert_no_difference "Course.count" do
      post admin_courses_url, params: {
        course: {
          name: "",
          start_time: "09:00",
          end_time: "08:00"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_select "h1", "Crea un nuovo corso"
    assert_select "li", text: /Il nome non può essere vuoto\./
    assert_select "li", text: /deve essere successivo all'orario di inizio/
  end

  test "admin renders the edit course form with current values" do
    sign_in_as users(:two)

    get edit_admin_course_url(courses(:agonisti))

    assert_response :success
    assert_select "h1", "Modifica il corso"
    assert_select "form[action=?]", admin_course_path(courses(:agonisti)) do
      assert_select 'input[name="_method"][value=patch]'
      assert_select 'input[name="course[name]"][value=?]', "Corso Agonistico"
      assert_select 'input[type=time][name="course[start_time]"][value="18:30"]'
      assert_select 'input[type=time][name="course[end_time]"][value="20:00"]'
      assert_select 'textarea[name="course[description]"]', text: /Corso dedicato a chi vuole competere/
      assert_select 'input[type=checkbox][name="course[monday]"][checked]'
      assert_select 'input[type=checkbox][name="course[friday]"][checked]'
      assert_select 'input[type=submit][value="Salva modifiche"]'
    end
  end

  test "admin updates a course including description and weekdays" do
    sign_in_as users(:two)
    course = courses(:afternoon_amateurs)

    patch admin_course_url(course), params: {
      course: {
        name: "Corso Aggiornato",
        start_time: "14:00",
        end_time: "15:30",
        description: "Nuova descrizione",
        monday: "0",
        tuesday: "1",
        wednesday: "0",
        thursday: "1",
        friday: "0"
      }
    }

    assert_redirected_to admin_settings_url(anchor: "corsi")
    assert_equal "Corso aggiornato con successo.", flash[:notice]

    course.reload
    assert_equal "Corso Aggiornato", course.name
    assert_equal "14:00", course.start_time.strftime("%H:%M")
    assert_equal "15:30", course.end_time.strftime("%H:%M")
    assert_equal "Nuova descrizione", course.description
    assert_not course.monday
    assert course.tuesday
    assert_not course.wednesday
    assert course.thursday
    assert_not course.friday
  end

  test "admin cannot update a course with invalid data" do
    sign_in_as users(:two)
    course = courses(:afternoon_amateurs)
    original_name = course.name

    patch admin_course_url(course), params: {
      course: {
        name: "Nome Valido",
        start_time: "15:00",
        end_time: "14:00"
      }
    }

    assert_response :unprocessable_entity
    assert_select "h1", "Modifica il corso"
    assert_select "li", text: /deve essere successivo all'orario di inizio/
    assert_equal original_name, course.reload.name
  end

  test "admin destroys a course without enrollments" do
    sign_in_as users(:two)
    course = courses(:afternoon_amateurs)

    assert_difference "Course.count", -1 do
      delete admin_course_url(course)
    end

    assert_redirected_to admin_settings_url(anchor: "corsi")
    assert_includes flash[:notice], "Corso Amatori Pomeridiani"
    assert_not Course.exists?(course.id)
  end

  test "admin cannot destroy a course with enrollments" do
    sign_in_as users(:two)
    course = courses(:agonisti)

    assert_no_difference "Course.count" do
      delete admin_course_url(course)
    end

    assert_redirected_to admin_settings_url(anchor: "corsi")
    assert_equal "Impossibile eliminare il corso: ci sono iscrizioni collegate.", flash[:alert]
    assert Course.exists?(course.id)
    assert course.enrollments.exists?
  end

  private

  def course_attributes
    {
      name: "Corso Nuovo",
      start_time: "09:00",
      end_time: "10:30",
      description: "Descrizione del nuovo corso",
      monday: "1",
      tuesday: "0",
      wednesday: "1",
      thursday: "0",
      friday: "1"
    }
  end
end
