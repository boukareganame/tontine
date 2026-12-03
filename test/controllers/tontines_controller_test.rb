require "test_helper"

class TontinesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @awa = users(:awa)
    @epargne = tontines(:epargne)
    @projet = tontines(:projet)
  end

  test "exige une connexion" do
    get tontines_path
    assert_redirected_to new_user_session_path
  end

  test "liste les tontines gérées et rejointes" do
    sign_in users(:issa)
    get tontines_path
    assert_response :success
    assert_select "h3", text: @epargne.name
    assert_select "h3", text: @projet.name
  end

  test "crée une tontine et y ajoute le gestionnaire comme membre" do
    sign_in @awa
    assert_difference("Tontine.count", 1) do
      post tontines_path, params: { tontine: { name: "Nouvelle", contribution_amount: 2500, frequency: "weekly", start_date: Date.current } }
    end

    tontine = Tontine.find_by!(name: "Nouvelle")
    assert_redirected_to members_tontine_path(tontine)
    assert @awa.member_of?(tontine)
    assert tontine.pending?
  end

  test "refuse une tontine invalide" do
    sign_in @awa
    assert_no_difference("Tontine.count") do
      post tontines_path, params: { tontine: { name: "", contribution_amount: 0, frequency: "yearly", start_date: "" } }
    end
    assert_response :unprocessable_entity
  end

  test "un non-membre ne voit pas la tontine" do
    sign_in users(:moussa)
    get tontine_path(@epargne)
    assert_redirected_to tontines_path
  end

  test "un membre voit la tontine et l'état du cycle" do
    sign_in users(:fatou)
    travel_to REFERENCE_DATE do
      get tontine_path(@epargne)
      assert_response :success
      assert_select "h1", text: @epargne.name
      assert_select "h2", text: "Cycle 2 : contributions"
    end
  end

  test "le gestionnaire voit les contributions à confirmer" do
    sign_in @awa
    travel_to REFERENCE_DATE do
      get tontine_path(@epargne)
      assert_select "h2", text: "Contributions à confirmer"
    end
  end

  test "le gestionnaire active une tontine en attente" do
    sign_in @awa
    patch activate_tontine_path(@projet)
    assert_redirected_to tontine_path(@projet)
    assert @projet.reload.active?
    assert_equal 2, @projet.distribution_schedules.count
  end

  test "un simple membre ne peut pas activer" do
    sign_in users(:issa)
    patch activate_tontine_path(@projet)
    assert_redirected_to tontine_path(@projet)
    assert @projet.reload.pending?
  end

  test "affiche et enregistre l'ordre des tours" do
    sign_in @awa
    get schedule_tontine_path(@projet)
    assert_response :success

    post save_schedule_tontine_path(@projet), params: { order: [ users(:issa).id, @awa.id ] }
    assert_redirected_to tontine_path(@projet)
    assert_equal [ users(:issa).id, @awa.id ], @projet.distribution_schedules.pluck(:beneficiary_id)
  end

  test "refuse un ordre incomplet" do
    sign_in @awa
    post save_schedule_tontine_path(@projet), params: { order: [ @awa.id ] }
    assert_response :unprocessable_entity
    assert_empty @projet.distribution_schedules
  end

  test "l'ordre des tours n'est plus modifiable une fois active" do
    sign_in @awa
    get schedule_tontine_path(@epargne)
    assert_redirected_to tontine_path(@epargne)
  end

  test "ne modifie plus le montant une fois la tontine active" do
    sign_in @awa
    patch tontine_path(@epargne), params: { tontine: { name: "Renommée", contribution_amount: 99_999 } }
    assert_redirected_to tontine_path(@epargne)

    @epargne.reload
    assert_equal "Renommée", @epargne.name
    assert_equal 5000, @epargne.contribution_amount
  end

  test "clôture une tontine active" do
    sign_in @awa
    patch close_tontine_path(@epargne)
    assert_redirected_to tontine_path(@epargne)
    assert @epargne.reload.completed?
  end

  test "supprime une tontine sans contribution confirmée" do
    sign_in @awa
    assert_difference("Tontine.count", -1) { delete tontine_path(@projet) }
    assert_redirected_to tontines_path
  end

  test "refuse de supprimer une tontine avec des contributions confirmées" do
    sign_in @awa
    assert_no_difference("Tontine.count") { delete tontine_path(@epargne) }
  end
end
