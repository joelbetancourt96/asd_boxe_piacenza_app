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
end
