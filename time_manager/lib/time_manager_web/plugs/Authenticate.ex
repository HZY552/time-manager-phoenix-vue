defmodule TimeManagerWeb.Plugs.Authenticate do
  import Plug.Conn
  import Phoenix.Controller
  alias TimeManagerWeb.Token

  def init(default), do: default

  def call(conn, _opts) do
    # 确保 cookies 被正确提取
    conn = fetch_cookies(conn)

    # 从 cookies 中获取名为 "token" 的 cookie
    case conn.cookies["token"] do
      nil ->
        unauthenticated(conn)

      token ->
        case Token.verify_and_validate(token) do
          {:ok, _claims} -> conn
          {:error, _reason} -> unauthenticated(conn)
        end
    end
  end

  defp unauthenticated(conn) do
    conn
    |> put_status(:unauthorized)
    |> json(%{error: "Invalid or missing token"})
    |> halt()  # 停止进一步处理
  end
end
