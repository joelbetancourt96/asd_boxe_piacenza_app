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
    assert_select "h2", text: "Notizie"
  end

  test "renders the settings sections as an accessible accordion with boxers open by default" do
    sign_in_as users(:two)

    get admin_settings_url

    assert_response :success
    assert_select "[data-accordion-toggle]", count: 4
    assert_select "button[type=button][aria-controls=pugili-panel][aria-expanded=true]", text: "Pugili"
    assert_select "button[type=button][aria-controls=corsi-panel][aria-expanded=false]", text: "Corsi"
    assert_select "button[type=button][aria-controls=dati-palestra-panel][aria-expanded=false]", text: "Dati palestra"
    assert_select "button[type=button][aria-controls=notizie-panel][aria-expanded=false]", text: "Notizie"
    assert_select "#pugili-panel[hidden]", count: 0
    assert_select "#corsi-panel[hidden][data-section-url=?]", admin_settings_courses_path
    assert_select "#dati-palestra-panel[hidden][data-section-url=?]", admin_settings_gym_info_path
    assert_select "#notizie-panel[hidden][data-section-url=?]", admin_settings_news_path
    assert_select "#pugili-panel", text: /Crea nuovi profili/
    assert_select "#dati-palestra-panel form", count: 0
    assert_no_match(/Corso Agonistico/, response.body)
    assert_no_match(/Vittoria in casa/, response.body)
    assert_no_match(/Prossimamente|In arrivo/, response.body)
  end

  test "redirects anonymous users from the courses section endpoint" do
    get admin_settings_courses_url

    assert_redirected_to login_url
  end

  test "redirects anonymous users from the news section endpoint" do
    get admin_settings_news_url

    assert_redirected_to login_url
  end

  test "redirects non admin users from the courses section endpoint" do
    sign_in_as users(:one)

    get admin_settings_courses_url

    assert_redirected_to login_url
  end

  test "redirects non admin users from the news section endpoint" do
    sign_in_as users(:one)

    get admin_settings_news_url

    assert_redirected_to login_url
  end

  test "renders the news section with dates, titles, photos and actions" do
    sign_in_as users(:two)
    news_posts(:match_home).images.attach(
      Rack::Test::UploadedFile.new(StringIO.new("\xFF\xD8\xFF\xD9".b), "image/jpeg", true, original_filename: "foto.jpg")
    )

    get admin_settings_news_url

    assert_response :success
    assert_select "table" do
      assert_select "caption", text: "Elenco delle notizie con data, titolo, foto e azioni"
      assert_select "th", text: "Data"
      assert_select "th", text: "Titolo"
      assert_select "th", text: "Foto"
      assert_select "th", text: "Azioni"
      assert_select "tbody tr", count: NewsPost.count
    end
    assert_includes css_select("tbody tr").first.text, "Vittoria in casa"
    assert_select "td", text: "10/12/2026"
    assert_select "td", text: "Vittoria in casa"
    assert_select "td", text: "1"
    assert_select "a[href=?]", edit_admin_news_post_path(news_posts(:match_home)), text: "Modifica"
    assert_select "form[action=?]", admin_news_post_path(news_posts(:match_home)) do
      assert_select "input[name=_method][value=delete]"
      assert_select "button", text: "Elimina"
    end
    assert_select "a[href=?]", news_path, text: "Vai a Notizie"
    assert_select "a[href=?]", new_admin_news_post_path, text: "Nuova notizia"
    assert_select "[data-mobile-news] li", count: NewsPost.count
  end

  test "marks hidden news in the news section" do
    news_posts(:match_away).update!(is_visible: false)
    sign_in_as users(:two)

    get admin_settings_news_url

    assert_response :success
    assert_select "tbody tr", text: /Trasferta a Parma.*Nascosta/ do
      assert_select "span", text: "Nascosta"
    end
    assert_select "[data-mobile-news] li", text: /Trasferta a Parma.*Nascosta/
  end

  test "renders the empty news state when there are no news" do
    NewsPost.delete_all
    sign_in_as users(:two)

    get admin_settings_news_url

    assert_response :success
    assert_select "table", count: 0
    assert_select "p", text: "Nessuna notizia pubblicata. Creane una nuova per iniziare."
  end

  test "renders the courses section with schedules, weekdays and actions" do
    sign_in_as users(:two)

    get admin_settings_courses_url

    assert_response :success
    assert_select "table" do
      assert_select "caption", text: "Elenco dei corsi con orari, giorni e azioni"
      assert_select "th", text: "Nome"
      assert_select "th", text: "Inizio"
      assert_select "th", text: "Fine"
      assert_select "th", text: "Giorni"
      assert_select "th", text: "Azioni"
      assert_select "tbody tr", count: Course.count
    end
    assert_includes css_select("tbody tr").first.text, "Corso Amatori Pomeridiani"
    assert_select "td", text: "Corso Agonistico"
    assert_select "td", text: "18:30"
    assert_select "td", text: "20:00"
    assert_select "td", text: "LUN - MAR - MER - GIO - VEN"
    assert_select "a[href=?]", edit_admin_course_path(courses(:agonisti)), text: "Modifica"
    assert_select "form[action=?]", admin_course_path(courses(:agonisti)) do
      assert_select "input[name=_method][value=delete]"
      assert_select "button", text: "Elimina"
    end
    assert_select "a[href=?]", courses_path, text: "Vai ai corsi"
    assert_select "a[href=?]", new_admin_course_path, text: "Nuovo corso"
    assert_select "[data-mobile-courses] li", count: Course.count
  end

  test "renders the empty courses state when there are no courses" do
    Enrollment.delete_all
    Course.delete_all
    sign_in_as users(:two)

    get admin_settings_courses_url

    assert_response :success
    assert_select "table", count: 0
    assert_select "p", text: "Nessun corso presente. Creane uno nuovo per iniziare."
  end

  test "shows the boxers table with search, sortable headers and inline actions" do
    sign_in_as users(:two)

    get admin_settings_url

    assert_select "form[action=?][method=get]", admin_settings_path(anchor: "pugili") do
      assert_select "input[name=q]"
      assert_select "input[name=visible]", count: 0
      assert_select "input[type=submit][value=Cerca]"
    end
    assert_select "th a", text: /Cognome/
    assert_select "th a", text: /Nome/
    assert_select "th", text: "Nickname"
    assert_select "th", text: /Peso \(kg\)/
    assert_select "th", text: "FPI Card"
    assert_select "th", text: "Visibile"
    assert_select "th", text: "Record"
    assert_select "tbody tr", count: 1
    assert_equal [ [ "Rossi", "Mario" ] ], table_names
    assert_select "td", text: "Il Toro"
    assert_select "td", text: "75.5"
    assert_select "tbody", text: /kg/, count: 0
    assert_select "td", text: "TESS001"
    assert_select "form[action=?]", admin_boxer_visibility_path(profiles(:one)) do
      assert_select "input[type=checkbox][name=visible][checked]"
    end
    assert_select "form[action=?]", admin_boxer_record_visibility_path(profiles(:one)) do
      assert_select "input[type=checkbox][name=show_record]"
      assert_select "input[type=checkbox][name=show_record][checked]", count: 0
    end
    assert_select "form[action=?]", admin_boxer_path(profiles(:one)) do
      assert_select "input[name=_method][value=delete]"
      assert_select "button", text: "Elimina"
    end
  end

  test "renders mobile boxer cards alongside the desktop table with unique ids" do
    sign_in_as users(:two)

    get admin_settings_url

    assert_select "table", count: 1
    assert_select "[data-mobile-boxers] li", count: 1
    assert_select "[data-mobile-boxers] li" do
      assert_select "p", text: /Rossi Mario/
      assert_select "p", text: "Il Toro"
      assert_select "dt", text: /Peso \(kg\)/
      assert_select "dd", text: "75.5"
      assert_select "dt", text: "FPI Card"
      assert_select "dd", text: "TESS001"
      assert_select "input[type=checkbox][id=?][checked]", "boxer_visible_mobile_#{profiles(:one).id}"
      assert_select "input[type=checkbox][id=?]", "boxer_show_record_mobile_#{profiles(:one).id}"
      assert_select "a[href=?]", edit_boxer_path(profiles(:one)), text: "Modifica"
      assert_select "form[action=?]", admin_boxer_path(profiles(:one)) do
        assert_select "button", text: "Elimina"
      end
    end

    ids = css_select("[id]").map { |node| node["id"] }
    assert_equal ids.uniq, ids
  end

  test "limits pagination links to a compact window on many pages" do
    create_boxer(first_name: "Extra", last_name: "Cognome")
    profiles(:one).update!(last_name: "Zzz")
    60.times do |index|
      create_boxer(first_name: format("Nome%02d", index), last_name: format("Aaa%02d", index))
    end
    sign_in_as users(:two)

    get admin_settings_url(page: 4)

    assert_select 'nav[aria-label="Paginazione pugili"] span[aria-hidden="true"]', text: "…"
    assert_select 'nav[aria-label="Paginazione pugili"] a[href=?]', admin_settings_path(anchor: "pugili"), text: "1"
    assert_select 'nav[aria-label="Paginazione pugili"] a[href=?]', admin_settings_path(page: 3, anchor: "pugili"), text: "3"
    assert_select 'nav[aria-label="Paginazione pugili"] span[aria-current="page"]', text: "4"
    assert_select 'nav[aria-label="Paginazione pugili"] a[href=?]', admin_settings_path(page: 5, anchor: "pugili"), text: "5"
    assert_select 'nav[aria-label="Paginazione pugili"] a', text: /\A\d+\z/, count: 4
  end

  test "sorts by last name ascending by default with first name as tie breaker" do
    create_boxer(first_name: "Luca", last_name: "Bianchi")
    create_boxer(first_name: "Anna", last_name: "Bianchi")
    sign_in_as users(:two)

    get admin_settings_url

    assert_equal [
      [ "Bianchi", "Anna" ],
      [ "Bianchi", "Luca" ],
      [ "Rossi", "Mario" ]
    ], table_names
  end

  test "sorts by first name and last name in both directions" do
    create_boxer(first_name: "Luca", last_name: "Bianchi")
    create_boxer(first_name: "Anna", last_name: "Bianchi")
    sign_in_as users(:two)

    get admin_settings_url(sort: "first_name", direction: "asc")
    assert_equal [
      [ "Bianchi", "Anna" ],
      [ "Bianchi", "Luca" ],
      [ "Rossi", "Mario" ]
    ], table_names

    get admin_settings_url(sort: "first_name", direction: "desc")
    assert_equal [
      [ "Rossi", "Mario" ],
      [ "Bianchi", "Luca" ],
      [ "Bianchi", "Anna" ]
    ], table_names

    get admin_settings_url(sort: "last_name", direction: "desc")
    assert_equal [
      [ "Rossi", "Mario" ],
      [ "Bianchi", "Anna" ],
      [ "Bianchi", "Luca" ]
    ], table_names
  end

  test "falls back to default ordering for invalid sort params" do
    create_boxer(first_name: "Luca", last_name: "Bianchi")
    sign_in_as users(:two)

    get admin_settings_url(sort: "id", direction: "sideways")

    assert_equal [
      [ "Bianchi", "Luca" ],
      [ "Rossi", "Mario" ]
    ], table_names
  end

  test "paginates boxers ten per page" do
    12.times do |index|
      create_boxer(first_name: format("Nome%02d", index), last_name: format("Cognome%02d", index))
    end
    sign_in_as users(:two)

    get admin_settings_url

    assert_select "tbody tr", count: 10
    assert_select "p", text: /Mostrati\s+1–10\s+di\s+13\s+pugili/
    assert_select 'nav[aria-label="Paginazione pugili"] a[href=?]', admin_settings_path(page: 2, anchor: "pugili"), text: "2"
    assert_select 'nav[aria-label="Paginazione pugili"] a', text: "Successiva"

    get admin_settings_url(page: 2)

    assert_select "tbody tr", count: 3
    assert_select "p", text: /Mostrati\s+11–13\s+di\s+13\s+pugili/
    assert_equal [
      [ "Cognome10", "Nome10" ],
      [ "Cognome11", "Nome11" ],
      [ "Rossi", "Mario" ]
    ], table_names
    assert_select 'nav[aria-label="Paginazione pugili"] a', text: "Precedente"

    get admin_settings_url(page: 99)

    assert_response :success
    assert_select "tbody tr", count: 3
  end

  test "searches boxers by first name, last name or full name" do
    create_boxer(first_name: "Marco", last_name: "Bianchi")
    create_boxer(first_name: "Luca", last_name: "Verdi")
    sign_in_as users(:two)

    get admin_settings_url(q: "marco")
    assert_equal [ [ "Bianchi", "Marco" ] ], table_names

    get admin_settings_url(q: "VERDI")
    assert_equal [ [ "Verdi", "Luca" ] ], table_names

    get admin_settings_url(q: "Mario Rossi")
    assert_equal [ [ "Rossi", "Mario" ] ], table_names

    get admin_settings_url(q: "rossi mario")
    assert_equal [ [ "Rossi", "Mario" ] ], table_names
  end

  test "escapes wildcard characters in search and shows empty state" do
    sign_in_as users(:two)

    get admin_settings_url(q: "%")

    assert_response :success
    assert_select "table", count: 0
    assert_select "p", text: /Nessun pugile trovato per “%”/
    assert_select "a[href=?]", admin_settings_path(anchor: "pugili"), text: "Azzera ricerca"
  end

  test "preserves list state in pagination, sort and row action links" do
    11.times do |index|
      create_boxer(first_name: format("Nome%02d", index), last_name: format("Cognome%02d", index))
    end
    page_two_boxer = Profile.find_by!(last_name: "Cognome09")
    sign_in_as users(:two)

    get admin_settings_url(q: "o", sort: "first_name", direction: "asc")

    assert_select "form[action=?]", admin_boxer_visibility_path(profiles(:one), q: "o", sort: "first_name")
    assert_select "form[action=?]", admin_boxer_path(profiles(:one), q: "o", sort: "first_name")
    assert_select 'nav[aria-label="Paginazione pugili"] a[href=?]', admin_settings_path(q: "o", sort: "first_name", page: 2, anchor: "pugili")

    get admin_settings_url(q: "o", sort: "first_name", direction: "asc", page: 2)

    assert_select "form[action=?]", admin_boxer_visibility_path(page_two_boxer, q: "o", sort: "first_name", page: 2)
    assert_select 'nav[aria-label="Paginazione pugili"] a[href=?]', admin_settings_path(q: "o", sort: "first_name", anchor: "pugili"), text: "Precedente"
  end

  test "admin root renders the settings dashboard" do
    sign_in_as users(:two)

    get admin_root_url

    assert_response :success
    assert_select "h1", /Impostazioni/
  end

  private

  def create_boxer(first_name:, last_name:)
    Profile.create!(first_name: first_name, last_name: last_name, profile_type: :atleta_agonista)
  end

  def table_names
    css_select("tbody tr").map do |row|
      row.css("td").first(2).map { |cell| cell.text.strip }
    end
  end
end
