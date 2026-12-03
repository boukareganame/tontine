require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "le nom complet et le téléphone sont obligatoires" do
    user = User.new(email: "x@example.com", password: "password")
    assert_not user.valid?
    assert user.errors[:full_name].any?
    assert user.errors[:phone_number].any?
  end

  test "initiales et prénom" do
    assert_equal "AO", users(:awa).initials
    assert_equal "Awa", users(:awa).first_name
  end

  test "owns? et member_of?" do
    assert users(:awa).owns?(tontines(:epargne))
    assert_not users(:issa).owns?(tontines(:epargne))
    assert users(:issa).member_of?(tontines(:epargne))
    assert_not users(:moussa).member_of?(tontines(:epargne))
  end

  test "tontines_with_due_contribution liste les tontines actives sans contribution au cycle en cours" do
    travel_to Date.new(2025, 3, 20) do
      assert_equal [ tontines(:epargne) ], users(:fatou).tontines_with_due_contribution
    end
    travel_to REFERENCE_DATE do
      assert_empty users(:fatou).tontines_with_due_contribution
    end
  end
end
