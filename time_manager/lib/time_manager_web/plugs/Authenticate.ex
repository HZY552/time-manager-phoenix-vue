defmodule TimeManagerWeb.Plugs.Authenticate do
  import Plug.Conn
  alias TimeManagerWeb.Token

  def init(default), do: default

  def call(conn, _opts) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] ->
        case Token.verify_and_validate(token) do
          {:ok, _claims} -> conn
          {:error, _reason} -> unauthenticated(conn)
        end

      _ ->
        unauthenticated(conn)
    end
  end

  defp unauthenticated(conn) do
    conn
    |> put_status(:unauthorized)
    |> halt()
  end
end
