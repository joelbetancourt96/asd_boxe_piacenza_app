require "test_helper"

class AthleteDetailTest < ActiveSupport::TestCase
  test "requires a unique fpi card id" do
    duplicate = AthleteDetail.new(
      profile: profiles(:two),
      fpi_card_id: athlete_details(:one).fpi_card_id,
      wins: 0,
      draws: 0,
      losses: 0,
      weight: 70,
      category: "Pesi Medi",
      is_pro: false
    )

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:fpi_card_id, :taken)
  end

  test "translates validation errors in italian and english" do
    detail = AthleteDetail.new(
      profile: profiles(:two),
      fpi_card_id: "",
      category: "",
      weight: "abc",
      wins: 0,
      draws: 0,
      losses: 0,
      is_pro: false
    )

    I18n.with_locale(:it) do
      assert_not detail.valid?
      assert_includes detail.errors.full_messages, "FPI Card ID non può essere vuoto"
      assert_includes detail.errors.full_messages, "Categoria non può essere vuoto"
      assert_includes detail.errors.full_messages, "Peso deve essere un numero"
    end

    I18n.with_locale(:en) do
      assert_not detail.valid?
      assert_includes detail.errors.full_messages, "FPI Card ID can't be blank"
      assert_includes detail.errors.full_messages, "Category can't be blank"
      assert_includes detail.errors.full_messages, "Weight must be a number"
    end
  end

  test "translates greater than weight error in italian and english" do
    detail = AthleteDetail.new(
      profile: profiles(:two),
      fpi_card_id: "TESS123",
      category: "Pesi Medi",
      weight: 0,
      wins: 0,
      draws: 0,
      losses: 0,
      is_pro: false
    )

    I18n.with_locale(:it) do
      assert_not detail.valid?
      assert_includes detail.errors.full_messages, "Peso deve essere maggiore di 0"
    end

    I18n.with_locale(:en) do
      assert_not detail.valid?
      assert_includes detail.errors.full_messages, "Weight must be greater than 0"
    end
  end
end
