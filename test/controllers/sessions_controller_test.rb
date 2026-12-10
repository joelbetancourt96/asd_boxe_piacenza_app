require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "login with unknown email fails gracefully" do
    post login_url, params: { email: "sconosciuto@example.com", password: "password123" }

    assert_response :unauthorized
    assert_equal "Email o password non validi.", flash[:alert]
  end

  test "login with wrong password fails gracefully" do
    post login_url, params: { email: users(:one).email, password: "password-sbagliata" }

    assert_response :unauthorized
    assert_equal "Email o password non validi.", flash[:alert]
  end

  test "login with valid credentials succeeds" do
    post login_url, params: { email: users(:one).email, password: "password123" }

    assert_redirected_to root_url
    assert_equal users(:one).id, session[:user_id]
  end
end
