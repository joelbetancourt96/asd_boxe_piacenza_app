require "test_helper"

class NewsPostTest < ActiveSupport::TestCase
  test "is valid with title and event date only" do
    news_post = NewsPost.new(title: "Nuova notizia", event_date: Date.new(2026, 12, 20))

    assert news_post.valid?
  end

  test "requires title and event date" do
    news_post = NewsPost.new

    assert_not news_post.valid?
    assert_includes news_post.errors[:title], "Il titolo non può essere vuoto."
    assert_includes news_post.errors[:event_date], "La data dell'evento non può essere vuota."
  end

  test "limits the title length" do
    news_post = NewsPost.new(title: "a" * 121, event_date: Date.new(2026, 12, 20))

    assert_not news_post.valid?
    assert_includes news_post.errors[:title], "Il titolo non può superare 120 caratteri."
  end

  test "accepts up to eight images" do
    news_post = NewsPost.new(
      title: "Galleria",
      event_date: Date.new(2026, 12, 20),
      images: Array.new(NewsPost::MAX_IMAGES) { |index| uploaded_photo("foto#{index}.jpg") }
    )

    assert news_post.valid?
  end

  test "rejects more than eight images" do
    news_post = NewsPost.new(
      title: "Galleria",
      event_date: Date.new(2026, 12, 20),
      images: Array.new(NewsPost::MAX_IMAGES + 1) { |index| uploaded_photo("foto#{index}.jpg") }
    )

    assert_not news_post.valid?
    assert_includes news_post.errors[:images], "Puoi caricare al massimo 8 foto."
  end

  test "counts persisted images only once when adding new images" do
    news_post = NewsPost.create!(
      title: "Galleria",
      event_date: Date.new(2026, 12, 20),
      images: Array.new(NewsPost::MAX_IMAGES - 2) { |index| uploaded_photo("foto#{index}.jpg") }
    )
    news_post.reload

    news_post.images.attach([ uploaded_photo("nuova1.jpg"), uploaded_photo("nuova2.jpg") ])

    assert news_post.valid?
    assert_empty news_post.errors[:images]
    assert news_post.save
    assert_equal NewsPost::MAX_IMAGES, news_post.reload.images.size
  end

  test "does not count images marked for removal toward the limit" do
    news_post = NewsPost.create!(
      title: "Galleria",
      event_date: Date.new(2026, 12, 20),
      images: Array.new(NewsPost::MAX_IMAGES) { |index| uploaded_photo("foto#{index}.jpg") }
    )
    news_post.reload
    removed_attachment = news_post.images.attachments.first

    news_post.removed_image_ids = [ removed_attachment.id ]
    news_post.images.attach(uploaded_photo("sostituta.jpg"))

    assert news_post.valid?
    assert_empty news_post.errors[:images]
  end

  test "rejects persisted images plus new images over the limit" do
    news_post = NewsPost.create!(
      title: "Galleria",
      event_date: Date.new(2026, 12, 20),
      images: Array.new(NewsPost::MAX_IMAGES - 1) { |index| uploaded_photo("foto#{index}.jpg") }
    )
    news_post.reload

    news_post.images.attach([ uploaded_photo("nuova1.jpg"), uploaded_photo("nuova2.jpg") ])

    assert_not news_post.valid?
    assert_includes news_post.errors[:images], "Puoi caricare al massimo 8 foto."
  end

  test "rejects images with an unsupported content type" do
    news_post = NewsPost.new(
      title: "Documento",
      event_date: Date.new(2026, 12, 20),
      images: [ uploaded_photo("nota.txt", "text/plain", bytes: "not an image".b) ]
    )

    assert_not news_post.valid?
    assert_includes news_post.errors[:images], "La foto nota.txt non è in un formato valido (JPEG, PNG o WebP)."
  end

  test "rejects images larger than the maximum size" do
    news_post = NewsPost.new(
      title: "Foto pesante",
      event_date: Date.new(2026, 12, 20),
      images: [ uploaded_photo("grande.jpg", "image/jpeg", bytes: "\xFF\xD8\xFF\xD9".b + ("x" * NewsPost::MAX_IMAGE_SIZE)) ]
    )

    assert_not news_post.valid?
    assert_includes news_post.errors[:images], "La foto grande.jpg supera il limite di 8 MB."
  end

  test "orders posts by event date descending" do
    assert_equal [ news_posts(:match_home), news_posts(:match_away), news_posts(:goal_achieved) ],
                 NewsPost.recent_first.to_a
  end

  private

  def uploaded_photo(filename = "foto.jpg", content_type = "image/jpeg", bytes: "\xFF\xD8\xFF\xD9".b)
    Rack::Test::UploadedFile.new(
      StringIO.new(bytes),
      content_type,
      true,
      original_filename: filename
    )
  end
end
