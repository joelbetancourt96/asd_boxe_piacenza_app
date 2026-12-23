require "test_helper"

class Admin::NewsPostsControllerTest < ActionDispatch::IntegrationTest
  test "redirects anonymous users to login on every news action" do
    get new_admin_news_post_url
    assert_redirected_to login_url

    assert_no_difference "NewsPost.count" do
      post admin_news_posts_url, params: { news_post: news_attributes }
    end
    assert_redirected_to login_url

    get edit_admin_news_post_url(news_posts(:match_home))
    assert_redirected_to login_url

    patch admin_news_post_url(news_posts(:match_home)), params: { news_post: { title: "Hacked" } }
    assert_redirected_to login_url
    assert_not_equal "Hacked", news_posts(:match_home).reload.title

    assert_no_difference "NewsPost.count" do
      delete admin_news_post_url(news_posts(:match_away))
    end
    assert_redirected_to login_url
  end

  test "redirects non admin users to login on every news action" do
    sign_in_as users(:one)

    get new_admin_news_post_url
    assert_redirected_to login_url

    assert_no_difference "NewsPost.count" do
      post admin_news_posts_url, params: { news_post: news_attributes }
    end
    assert_redirected_to login_url

    get edit_admin_news_post_url(news_posts(:match_home))
    assert_redirected_to login_url

    patch admin_news_post_url(news_posts(:match_home)), params: { news_post: { title: "Hacked" } }
    assert_redirected_to login_url
    assert_not_equal "Hacked", news_posts(:match_home).reload.title

    assert_no_difference "NewsPost.count" do
      delete admin_news_post_url(news_posts(:match_away))
    end
    assert_redirected_to login_url
  end

  test "admin renders the new news form" do
    sign_in_as users(:two)

    get new_admin_news_post_url

    assert_response :success
    assert_select "h1", "Crea una nuova notizia"
    assert_select "form[action=?][method=post]", admin_news_posts_path do
      assert_select 'input[name="news_post[title]"][required][maxlength="120"]'
      assert_select 'input[type=date][name="news_post[event_date]"][required]'
      assert_select 'textarea[name="news_post[description]"]'
      assert_select 'input[type=checkbox][name="news_post[is_visible]"][checked]'
      assert_select 'input[type=file][name="news_post[images][]"][multiple][accept="image/jpeg,image/png,image/webp"]'
      assert_select 'input[type=submit][value="Crea notizia"]'
    end
    assert_select "a[href=?]", admin_settings_path(anchor: "notizie"), text: "Annulla"
  end

  test "admin creates a news post with description and multiple images" do
    sign_in_as users(:two)

    assert_difference "NewsPost.count", 1 do
      post admin_news_posts_url, params: {
        news_post: news_attributes.merge(
          images: [ uploaded_photo("prima.jpg"), uploaded_photo("seconda.jpg") ]
        )
      }
    end

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_equal "Notizia creata con successo.", flash[:notice]

    news_post = NewsPost.order(:id).last
    assert_equal "Nuova notizia", news_post.title
    assert_equal Date.new(2026, 12, 15), news_post.event_date
    assert_equal "Descrizione della notizia", news_post.description
    assert_equal 2, news_post.images.size
  end

  test "admin creates a news post without images or description" do
    sign_in_as users(:two)

    assert_difference "NewsPost.count", 1 do
      post admin_news_posts_url, params: {
        news_post: { title: "Solo titolo", event_date: "2026-12-15" }
      }
    end

    assert_redirected_to admin_settings_url(anchor: "notizie")
    news_post = NewsPost.order(:id).last
    assert_equal "Solo titolo", news_post.title
    assert_nil news_post.description
    assert news_post.is_visible?
    assert_not news_post.images.attached?
  end

  test "admin creates a hidden news post" do
    sign_in_as users(:two)

    assert_difference "NewsPost.count", 1 do
      post admin_news_posts_url, params: {
        news_post: { title: "Notizia nascosta", event_date: "2026-12-15", is_visible: "0" }
      }
    end

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_not NewsPost.order(:id).last.is_visible?
  end

  test "admin cannot create a news post with invalid data" do
    sign_in_as users(:two)

    assert_no_difference "NewsPost.count" do
      post admin_news_posts_url, params: { news_post: { title: "", event_date: "" } }
    end

    assert_response :unprocessable_entity
    assert_select "h1", "Crea una nuova notizia"
    assert_select "li", text: /Il titolo non può essere vuoto\./
    assert_select "li", text: /La data dell'evento non può essere vuota\./
  end

  test "admin renders the edit form with values and existing images" do
    news_post = news_posts(:match_home)
    attachment = news_post.images.attach(uploaded_photo("esistente.jpg")).first
    sign_in_as users(:two)

    get edit_admin_news_post_url(news_post)

    assert_response :success
    assert_select "h1", "Modifica la notizia"
    assert_select "form[action=?]", admin_news_post_path(news_post) do
      assert_select 'input[name="_method"][value=patch]'
      assert_select 'input[name="news_post[title]"][value="Vittoria in casa"]'
      assert_select 'input[type=date][name="news_post[event_date]"][value="2026-12-10"]'
      assert_select 'textarea[name="news_post[description]"]', text: /Grande vittoria/
      assert_select 'input[type=checkbox][name="news_post[is_visible]"][checked]'
      assert_select 'input[type=checkbox][name="news_post[remove_image_ids][]"][value=?].sr-only', attachment.id
      assert_select "label[for=?][title='Rimuovi foto']", "remove_image_id_#{attachment.id}" do
        assert_select "svg"
        assert_select "span.sr-only", text: "Rimuovi foto"
      end
      assert_select "div[class*='has-[:checked]:hidden']"
      assert_select "img[src*=?]", "active_storage"
      assert_select 'input[type=submit][value="Salva modifiche"]'
    end
    assert_select "a[href=?]", admin_settings_path(anchor: "notizie"), text: "Annulla"
    assert_no_match(/>Rimuovi</, response.body)
  end

  test "admin updates a news post visibility" do
    news_post = news_posts(:match_home)
    sign_in_as users(:two)

    patch admin_news_post_url(news_post), params: { news_post: { is_visible: "0" } }

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_not news_post.reload.is_visible?
  end

  test "admin updates a news post and replaces an image" do
    news_post = news_posts(:match_home)
    news_post.images.attach([ uploaded_photo("vecchia1.jpg"), uploaded_photo("vecchia2.jpg") ])
    news_post.reload
    removed_attachment = news_post.images.attachments.first
    removed_blob_id = removed_attachment.blob.id
    sign_in_as users(:two)

    patch admin_news_post_url(news_post), params: {
      news_post: {
        title: "Titolo aggiornato",
        event_date: "2026-12-18",
        description: "Descrizione aggiornata",
        remove_image_ids: [ removed_attachment.id ],
        images: [ uploaded_photo("nuova.jpg") ]
      }
    }

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_equal "Notizia aggiornata con successo.", flash[:notice]

    news_post.reload
    assert_equal "Titolo aggiornato", news_post.title
    assert_equal Date.new(2026, 12, 18), news_post.event_date
    assert_equal "Descrizione aggiornata", news_post.description
    assert_equal 2, news_post.reload.images.size
    assert_not ActiveStorage::Attachment.exists?(removed_attachment.id)
    assert_not ActiveStorage::Blob.exists?(removed_blob_id)
  end

  test "admin adds images to an existing news post within the limit" do
    news_post = news_posts(:match_home)
    news_post.images.attach(Array.new(5) { |index| uploaded_photo("esistente#{index}.jpg") })
    news_post.reload
    existing_attachment_ids = news_post.images.attachments.pluck(:id)
    sign_in_as users(:two)

    patch admin_news_post_url(news_post), params: {
      news_post: {
        title: news_post.title,
        event_date: news_post.event_date.iso8601,
        description: news_post.description,
        images: [ "", uploaded_photo("nuova1.jpg"), uploaded_photo("nuova2.jpg") ]
      }
    }

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_equal "Notizia aggiornata con successo.", flash[:notice]

    news_post.reload
    assert_equal 7, news_post.images.size
    remaining_attachment_ids = news_post.images.attachments.map(&:id)
    assert_equal existing_attachment_ids.sort, (remaining_attachment_ids & existing_attachment_ids).sort
  end

  test "admin removes an image and adds a new one at the photo limit" do
    news_post = news_posts(:match_home)
    news_post.images.attach(Array.new(NewsPost::MAX_IMAGES) { |index| uploaded_photo("foto#{index}.jpg") })
    news_post.reload
    removed_attachment = news_post.images.attachments.first
    removed_blob_id = removed_attachment.blob.id
    sign_in_as users(:two)

    patch admin_news_post_url(news_post), params: {
      news_post: {
        title: news_post.title,
        event_date: news_post.event_date.iso8601,
        description: news_post.description,
        remove_image_ids: [ removed_attachment.id ],
        images: [ "", uploaded_photo("sostituta.jpg") ]
      }
    }

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_equal "Notizia aggiornata con successo.", flash[:notice]

    news_post.reload
    assert_equal NewsPost::MAX_IMAGES, news_post.images.size
    assert_not ActiveStorage::Attachment.exists?(removed_attachment.id)
    assert_not ActiveStorage::Blob.exists?(removed_blob_id)
  end

  test "admin keeps an image selected for removal when the update fails validation" do
    news_post = news_posts(:match_home)
    attachment = news_post.images.attach(uploaded_photo("da-conservare.jpg")).first
    blob_id = attachment.blob.id
    sign_in_as users(:two)

    patch admin_news_post_url(news_post), params: {
      news_post: {
        title: "",
        remove_image_ids: [ attachment.id ]
      }
    }

    assert_response :unprocessable_entity
    assert_equal "Vittoria in casa", news_post.reload.title
    assert_equal 1, news_post.images.size
    assert ActiveStorage::Attachment.exists?(attachment.id)
    assert ActiveStorage::Blob.exists?(blob_id)
  end

  test "admin cannot update a news post with invalid data" do
    sign_in_as users(:two)
    news_post = news_posts(:match_home)

    patch admin_news_post_url(news_post), params: { news_post: { title: "" } }

    assert_response :unprocessable_entity
    assert_select "h1", "Modifica la notizia"
    assert_select "li", text: /Il titolo non può essere vuoto\./
    assert_equal "Vittoria in casa", news_post.reload.title
  end

  test "admin update with invalid data and a new image re-renders the form without broken previews" do
    sign_in_as users(:two)
    news_post = news_posts(:match_home)

    patch admin_news_post_url(news_post), params: {
      news_post: { title: "", images: [ uploaded_photo("nuova.jpg") ] }
    }

    assert_response :unprocessable_entity
    assert_includes response.body, "Le nuove foto selezionate non sono state salvate"
    assert_select 'img[src*="active_storage"]', count: 0
  end

  test "admin destroys a news post and purges its images" do
    news_post = news_posts(:match_away)
    attachment = news_post.images.attach(uploaded_photo("da-eliminare.jpg")).first
    blob_id = attachment.blob.id
    sign_in_as users(:two)

    assert_difference "NewsPost.count", -1 do
      delete admin_news_post_url(news_post)
    end

    assert_redirected_to admin_settings_url(anchor: "notizie")
    assert_includes flash[:notice], "Trasferta a Parma"
    assert_not NewsPost.exists?(news_post.id)
    assert_not ActiveStorage::Attachment.exists?(attachment.id)
    assert_not ActiveStorage::Blob.exists?(blob_id)
  end

  private

  def news_attributes
    {
      title: "Nuova notizia",
      event_date: "2026-12-15",
      description: "Descrizione della notizia"
    }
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
