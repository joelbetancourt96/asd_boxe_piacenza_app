require "test_helper"

class GymInfoTest < ActiveSupport::TestCase
  setup do
    @gym_info = gym_infos(:asd_boxe_piacenza)
  end

  test "is valid with the existing data" do
    assert @gym_info.valid?
  end

  test "requires the mandatory fields" do
    {
      gym_name: "Il nome della palestra non può essere vuoto.",
      gym_address: "L'indirizzo non può essere vuoto.",
      city: "La città non può essere vuota.",
      info_email: "L'email informazioni non può essere vuota.",
      vat_number: "La partita IVA non può essere vuota."
    }.each do |field, message|
      gym_info = gym_infos(:asd_boxe_piacenza)
      gym_info.public_send("#{field}=", "")
      gym_info.valid?

      assert_includes gym_info.errors[field], message
    end
  end

  test "allows optional fields to be blank" do
    @gym_info.assign_attributes(
      gym_subaddress: "",
      zip_code: "",
      registered_office_address: "",
      phone: "",
      mobile_phone: "",
      fiscal_code: ""
    )

    assert @gym_info.valid?
  end

  test "requires a valid information email" do
    @gym_info.info_email = "non-valida"

    assert_not @gym_info.valid?
    assert_includes @gym_info.errors[:info_email], "L'email informazioni non è valida."
  end

  test "enforces the maximum lengths of the database columns" do
    @gym_info.assign_attributes(
      gym_name: "a" * 101,
      zip_code: "1" * 11,
      city: "c" * 51,
      vat_number: "1" * 12,
      fiscal_code: "f" * 17
    )

    assert_not @gym_info.valid?
    assert_includes @gym_info.errors[:gym_name], "Il nome della palestra non può superare 100 caratteri."
    assert_includes @gym_info.errors[:zip_code], "Il CAP non può superare 10 caratteri."
    assert_includes @gym_info.errors[:city], "La città non può superare 50 caratteri."
    assert_includes @gym_info.errors[:vat_number], "La partita IVA non può superare 11 caratteri."
    assert_includes @gym_info.errors[:fiscal_code], "Il codice fiscale non può superare 16 caratteri."
  end

  test "allows only one record" do
    duplicate = GymInfo.new(
      gym_name: "Seconda palestra",
      gym_address: "Via Roma 1",
      city: "Piacenza",
      info_email: "seconda@example.com",
      vat_number: "12345678901"
    )

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:base], "Esiste già un record dei dati della palestra."
  end

  test "returns the current record from the cache" do
    assert_equal @gym_info, GymInfo.current
  end

  test "refreshes the cached record after an update" do
    original_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new

    assert_equal "ASD Boxe Piacenza", GymInfo.current.gym_name

    @gym_info.update!(gym_name: "ASD Boxe Piacenza Aggiornata")

    assert_equal "ASD Boxe Piacenza Aggiornata", GymInfo.current.gym_name
  ensure
    Rails.cache = original_cache
  end
end
