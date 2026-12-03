require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "la page d'accueil est publique" do
    get root_path
    assert_response :success
    assert_select "h1", /Gérez vos tontines/
  end

  test "l'accueil redirige un utilisateur connecté vers le tableau de bord" do
    sign_in users(:awa)
    get root_path
    assert_redirected_to dashboard_path
  end

  test "le tableau de bord exige une connexion" do
    get dashboard_path
    assert_redirected_to new_user_session_path
  end

  test "le tableau de bord signale les contributions à payer" do
    sign_in users(:fatou)
    travel_to Date.new(2025, 3, 20) do
      get dashboard_path
      assert_response :success
      assert_select "h2", text: "Contributions à payer"
      assert_select "h3", text: tontines(:epargne).name
    end
  end
end
