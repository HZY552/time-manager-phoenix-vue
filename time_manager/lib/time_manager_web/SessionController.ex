defmodule TimeManagerWeb.SessionController do
  use TimeManagerWeb, :controller
  alias TimeManager.Accounts
  alias TimeManagerWeb.Token

  @expiry_time 86400

  def login(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate_user(email, password) do
      {:ok, user} ->
        claims = %{"sub" => user.id, "role" => user.role, "exp" => Joken.current_time() + @expiry_time}
        token = Token.generate_user_token(claims)
        json(conn, %{token: token, user_id: user.id})

      :error ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Invalid email or password"})
    end
  end
end