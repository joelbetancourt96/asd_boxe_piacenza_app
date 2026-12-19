require "test_helper"

class ProfileTest < ActiveSupport::TestCase
  test "is valid without an associated user" do
    profile = Profile.new(first_name: "Luca", last_name: "Bianchi", profile_type: :atleta_agonista)

    assert profile.valid?
    assert_nil profile.user
  end
end
