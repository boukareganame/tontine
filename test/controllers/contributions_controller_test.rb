require "test_helper"

class ContributionsControllerTest < ActionDispatch::IntegrationTest
  setup { @epargne = tontines(:epargne) }

  test "affiche le formulaire de paiement avec le montant imposé" do
    sign_in users(:fatou)
    travel_to Date.new(2025, 3, 20) do
      get new_tontine_contribution_path(@epargne)
      assert_response :success
      assert_select "input[type=radio][name='payment[payment_method]']", Payment.payment_methods.size
    end
  end

  test "un membre paie par mobile money et la contribution est confirmée" do
    sign_in users(:fatou)
    travel_to Date.new(2025, 3, 20) do
      assert_difference([ "Contribution.count", "Payment.count" ], 1) do
        post tontine_contributions_path(@epargne), params: { payment: { payment_method: "orange_money" } }
      end

      contribution = @epargne.contributions.find_by!(user: users(:fatou), cycle_number: 3)
      assert_redirected_to tontine_contribution_path(@epargne, contribution)
      assert contribution.confirmed?
      assert contribution.payment.completed?
      assert_equal 5000, contribution.amount
    end
  end

  test "un virement bancaire reste en attente de confirmation" do
    sign_in users(:fatou)
    travel_to Date.new(2025, 3, 20) do
      post tontine_contributions_path(@epargne), params: { payment: { payment_method: "bank_transfer" } }

      contribution = @epargne.contributions.find_by!(user: users(:fatou), cycle_number: 3)
      assert contribution.pending?
      assert contribution.payment.processing?
    end
  end

  test "refuse un moyen de paiement inconnu" do
    sign_in users(:fatou)
    travel_to Date.new(2025, 3, 20) do
      assert_no_difference([ "Contribution.count", "Payment.count" ]) do
        post tontine_contributions_path(@epargne), params: { payment: { payment_method: "especes" } }
      end
      assert_response :unprocessable_entity
    end
  end

  test "impossible de payer deux fois le même cycle" do
    sign_in users(:awa)
    travel_to REFERENCE_DATE do
      get new_tontine_contribution_path(@epargne)
      assert_redirected_to tontine_contribution_path(@epargne, contributions(:awa_c2))

      assert_no_difference("Contribution.count") do
        post tontine_contributions_path(@epargne), params: { payment: { payment_method: "orange_money" } }
      end
      assert_response :unprocessable_entity
    end
  end

  test "pas de contribution pour une tontine en attente" do
    sign_in users(:awa)
    get new_tontine_contribution_path(tontines(:projet))
    assert_redirected_to tontine_path(tontines(:projet))
  end

  test "un non-membre ne peut pas contribuer" do
    sign_in users(:moussa)
    travel_to REFERENCE_DATE do
      post tontine_contributions_path(@epargne), params: { payment: { payment_method: "orange_money" } }
      assert_redirected_to tontines_path
    end
  end

  test "le gestionnaire confirme un virement en attente" do
    sign_in users(:awa)
    patch confirm_tontine_contribution_path(@epargne, contributions(:issa_c2))
    assert_redirected_to tontine_path(@epargne)
    assert contributions(:issa_c2).reload.confirmed?
    assert payments(:issa_c2_payment).reload.completed?
  end

  test "le gestionnaire rejette un virement en attente" do
    sign_in users(:awa)
    patch reject_tontine_contribution_path(@epargne, contributions(:issa_c2))
    assert_redirected_to tontine_path(@epargne)
    assert contributions(:issa_c2).reload.rejected?
    assert payments(:issa_c2_payment).reload.failed?
  end

  test "un membre ne peut pas confirmer une contribution" do
    sign_in users(:fatou)
    patch confirm_tontine_contribution_path(@epargne, contributions(:issa_c2))
    assert_redirected_to tontine_path(@epargne)
    assert contributions(:issa_c2).reload.pending?
  end

  test "affiche le reçu et l'historique" do
    sign_in users(:issa)
    get tontine_contribution_path(@epargne, contributions(:issa_c2))
    assert_response :success
    assert_select "h1", /Issa Kaboré/

    get tontine_contributions_path(@epargne)
    assert_response :success
    assert_select "table tbody tr", 6
  end
end
