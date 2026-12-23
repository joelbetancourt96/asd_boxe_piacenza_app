require "test_helper"

class NewsControllerTest < ActionDispatch::IntegrationTest
  setup do
    travel_to Time.zone.local(2026, 12, 23, 12)
  end

  teardown do
    travel_back
  end

  test "renders the public news page for every visitor" do
    get news_url

    assert_response :success
    assert_select "h1", "NOTIZIE"
    assert_select "main.relative" do
      assert_select "div[style*=about_us]"
    end
    assert_select "div.inline-block" do
      assert_select "h1", "NOTIZIE"
      assert_select "div[class*='w-full'][class*='bg-gradient-to-r']"
    end
    assert_select "article", count: 1
    assert_select "article h2", text: "Vittoria in casa"
    assert_select "form", count: 0
    assert_select "a[href=?]", new_admin_news_post_path, count: 0
  end

  test "shows the latest past event first then upcoming events from the nearest" do
    NewsPost.delete_all
    create_news("Evento vecchio", Date.new(2026, 12, 1))
    create_news("Ultimo evento passato", Date.new(2026, 12, 20))
    create_news("Evento di oggi", Date.new(2026, 12, 23))
    create_news("Domani", Date.new(2026, 12, 24))
    create_news("Il prossimo mese", Date.new(2027, 1, 15))

    get news_url

    titles = css_select("article h2").map { |node| node.text.strip }
    assert_equal [ "Ultimo evento passato", "Evento di oggi", "Domani", "Il prossimo mese" ], titles
  end

  test "selects only one past event and five upcoming visible events" do
    NewsPost.delete_all
    create_news("Evento troppo vecchio", Date.new(2026, 11, 1))
    create_news("Ultimo passato", Date.new(2026, 12, 20))
    create_news("Futuro 1", Date.new(2026, 12, 24))
    create_news("Futuro 2", Date.new(2026, 12, 25))
    create_news("Futuro 3", Date.new(2026, 12, 26))
    create_news("Futuro 4", Date.new(2026, 12, 27))
    create_news("Futuro 5", Date.new(2026, 12, 28))
    create_news("Futuro 6", Date.new(2026, 12, 29))
    create_news("Nascosto", Date.new(2026, 12, 23), visible: false)

    get news_url

    titles = css_select("article h2").map { |node| node.text.strip }
    assert_equal [ "Ultimo passato", "Futuro 1", "Futuro 2", "Futuro 3", "Futuro 4", "Futuro 5" ], titles
    assert_select "article", count: 6
    assert_select "nav[aria-label=?]", "Paginazione notizie", count: 0

    get news_url(page: 2)

    assert_response :success
    assert_select "article", count: 6
  end

  test "hides news marked as not visible" do
    NewsPost.delete_all
    create_news("Visibile", Date.new(2026, 12, 24), visible: true)
    create_news("Nascosta", Date.new(2026, 12, 25), visible: false)

    get news_url

    assert_select "article", count: 1
    assert_select "article h2", text: "Visibile"
    assert_select "article h2", text: "Nascosta", count: 0
  end

  test "masks the latest past event with a closed badge and dark overlay" do
    NewsPost.delete_all
    past = create_news("Ultimo evento passato", Date.new(2026, 12, 20))
    future = create_news("Prossimo evento", Date.new(2026, 12, 24))
    past.images.attach(uploaded_photo("passato.jpg"))
    future.images.attach(uploaded_photo("futuro.jpg"))

    get news_url

    assert_select "article", text: /Ultimo evento passato/ do
      assert_select "span", text: "Evento concluso"
      assert_select "div[class*='bg-slate-950/55']"
      assert_select "button[data-news-gallery-image]", count: 1
    end
    assert_select "article", text: /Prossimo evento/ do
      assert_select "span", text: "Evento concluso", count: 0
      assert_select "div[class*='bg-slate-950/55']", count: 0
    end
  end

  test "renders the empty state when there are no news" do
    NewsPost.delete_all

    get news_url

    assert_response :success
    assert_select "p", text: "Nessuna notizia pubblicata al momento."
    assert_select "article", count: 0
  end

  test "shows cover and additional images when attached" do
    news_post = news_posts(:match_home)
    3.times { |index| news_post.images.attach(uploaded_photo("foto#{index}.jpg")) }

    get news_url

    assert_response :success
    assert_select "article", text: /Vittoria in casa/ do
      assert_select "img", count: 3
      assert_select "img[loading=lazy]"
    end
  end

  test "shows a full screen gallery with trigger buttons for each event image" do
    news_post = news_posts(:match_home)
    3.times { |index| news_post.images.attach(uploaded_photo("foto#{index}.jpg")) }

    get news_url

    assert_response :success
    assert_select "article[data-news-gallery][data-news-gallery-title=?]", "Vittoria in casa" do
      assert_select "button[data-news-gallery-image][data-full-url]", count: 3
      assert_select "button[data-news-gallery-image][aria-label=?]", "Apri foto di Vittoria in casa", count: 3
      assert_select "button[data-news-gallery-image] img", count: 3
    end
    assert_select "dialog#news-lightbox[data-news-lightbox][data-counter-template=?]", "Foto {current} di {total}", count: 1 do
      assert_select "[data-news-lightbox-title]"
      assert_select "[data-news-lightbox-date]"
      assert_select "img[data-news-lightbox-image]"
      assert_select "button[data-news-lightbox-close][aria-label=?]", "Chiudi"
      assert_select "button[data-news-lightbox-prev][aria-label=?]", "Foto precedente"
      assert_select "button[data-news-lightbox-next][aria-label=?]", "Foto successiva"
      assert_select "[data-news-lightbox-counter]"
    end
  end

  test "does not render gallery triggers when news have no images" do
    NewsPost.delete_all
    create_news("Senza foto", Date.new(2026, 12, 24))

    get news_url

    assert_response :success
    assert_select "button[data-news-gallery-image]", count: 0
  end

  test "shows news without images without broken image tags" do
    news_posts(:match_home).images.purge
    news_posts(:match_away).images.purge

    get news_url

    assert_response :success
    assert_select "article img", count: 0
  end

  test "loads the news gallery module through the importmap" do
    get news_url

    assert_response :success
    assert_select "script[type=importmap]", count: 1 do |elements|
      importmap = JSON.parse(elements.first.text)
      assert importmap["imports"].key?("news_gallery")
    end
  end

  test "inserts the news link in the navigation for everyone" do
    get root_url

    assert_select 'a[href="/notizie"]', text: "Notizie", count: 2
  end

  private

  def create_news(title, event_date, visible: true)
    NewsPost.create!(title: title, event_date: event_date, is_visible: visible)
  end

  def uploaded_photo(filename)
    Rack::Test::UploadedFile.new(
      StringIO.new("\xFF\xD8\xFF\xD9".b),
      "image/jpeg",
      true,
      original_filename: filename
    )
  end
end
