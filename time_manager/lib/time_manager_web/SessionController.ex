defmodule TimeManagerWeb.SessionController do
  use TimeManagerWeb, :controller
  import Plug.Conn
  alias TimeManager.Accounts
  alias TimeManagerWeb.Token

  @expiry_time 86400

  def login(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate_user(email, password) do
      {:ok, user} ->
        claims = %{"sub" => user.id, "role" => user.role, "exp" => Joken.current_time() + @expiry_time}
        token = Token.generate_user_token(claims)
        conn
        |> fetch_session()
        |> put_session(:user_id, user.id)
        |> put_resp_cookie("token", token, http_only: true, secure: false, same_site: "Lax")
        |> json(%{token: token, user_id: user.id})

      :error ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Invalid email or password"})
    end
  end

  def check_login(conn, _params) do
    # 确保 cookies 被正确提取
    conn = fetch_cookies(conn)

    # 从 cookies 中获取名为 "token" 的 cookie
    token = conn.cookies["token"]
    IO.inspect(token, label: "Received token from cookies")

    case token do
      nil ->
        unauthenticated(conn)

      _ ->
        case Token.verify_and_validate_token(token) do
          {:ok, claims} ->
            user_id = Map.get(claims, "sub", "Unknown User ID")
            user_role = Map.get(claims, "role", "Unknown Role")
            json(conn, %{user_id: user_id, role: user_role, message: "Authenticated"})

          {:error, reason} ->
            IO.inspect(reason, label: "Token verification failed")
            unauthenticated(conn)
        end
    end
  end

  def unauthenticated(conn) do
    conn
    |> put_status(:unauthorized)
    |> json(%{error: "Unauthorized"})
  end
end
