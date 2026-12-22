require "test_helper"

class NewsControllerTest < ActionDispatch::IntegrationTest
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
    assert_select "article", count: NewsPost.count
    assert_select "form", count: 0
    assert_select "a[href=?]", new_admin_news_post_path, count: 0
  end

  test "shows the newest news first" do
    get news_url

    titles = css_select("article h2").map { |node| node.text.strip }
    assert_equal [ "Vittoria in casa", "Trasferta a Parma", "Obiettivo raggiunto" ], titles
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

  test "shows news without images without broken image tags" do
    news_posts(:match_home).images.purge
    news_posts(:match_away).images.purge

    get news_url

    assert_response :success
    assert_select "article img", count: 0
  end

  test "paginates news six per page" do
    8.times do |index|
      NewsPost.create!(
        title: "Notizia extra #{index}",
        event_date: Date.new(2026, 10, index + 1),
        description: "Descrizione extra"
      )
    end

    get news_url

    assert_select "article", count: 6
    assert_select "nav[aria-label=?]", "Paginazione notizie" do
      assert_select 'span[aria-current="page"]', text: "1"
      assert_select "a[href=?]", news_path(page: 2), text: "2"
      assert_select "a", text: "Successiva"
    end

    get news_url(page: 2)

    assert_select "article", count: 5
    assert_select 'nav[aria-label="Paginazione notizie"]' do
      assert_select 'span[aria-current="page"]', text: "2"
      assert_select "a[href=?]", news_path(page: 1), text: "Precedente"
    end

    get news_url(page: 99)

    assert_response :success
    assert_select "article", count: 5
  end

  test "inserts the news link in the navigation for everyone" do
    get root_url

    assert_select 'a[href="/notizie"]', text: "Notizie", count: 2
  end

  private

  def uploaded_photo(filename)
    Rack::Test::UploadedFile.new(
      StringIO.new("\xFF\xD8\xFF\xD9".b),
      "image/jpeg",
      true,
      original_filename: filename
    )
  end
end
