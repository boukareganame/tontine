require "test_helper"

class DistributionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @epargne = tontines(:epargne)
    @c2 = distribution_schedules(:epargne_c2)
    @c3 = distribution_schedules(:epargne_c3)
  end

  test "le gestionnaire verse un tour échu à un bénéficiaire à jour" do
    sign_in users(:awa)
    travel_to REFERENCE_DATE do
      assert_enqueued_emails 1 do
        patch distribute_tontine_distribution_path(@epargne, @c2)
      end
      assert_redirected_to tontine_path(@epargne)
      assert @c2.reload.distributed?
      assert tontine_memberships(:epargne_fatou).reload.received_fund?
    end
  end

  test "refuse un tour non échu" do
    sign_in users(:awa)
    travel_to REFERENCE_DATE do
      patch distribute_tontine_distribution_path(@epargne, @c3)
      assert_redirected_to tontine_path(@epargne)
      assert @c3.reload.scheduled?
      assert_match(/cycle 3 non atteint/, flash[:alert])
    end
  end

  test "un membre ne peut pas verser un tour" do
    sign_in users(:fatou)
    travel_to REFERENCE_DATE do
      patch distribute_tontine_distribution_path(@epargne, @c2)
      assert_redirected_to tontine_path(@epargne)
      assert @c2.reload.scheduled?
    end
  end
end
