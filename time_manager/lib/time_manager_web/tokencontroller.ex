defmodule TimeManagerWeb.Token do
  import Plug.Conn
  use Joken.Config  # config

  def generate_user_token(claims) do
    token = TimeManagerWeb.Token.generate_and_sign!(claims)
    token
  end

  def verify_and_validate_token(token) do
    # 使用默认签名器验证 token
    claims = TimeManagerWeb.Token.verify_and_validate(token)
    claims
  end

  def get_user_id_from_token(token) do
    case verify_and_validate_token(token) do
      {:ok, claims} ->
        case Map.fetch(claims, "sub") do
          {:ok, user_id} -> {:ok, user_id}
          :error -> {:error, "User ID not found in token"}
        end
      {:error, reason} ->
        {:error, reason}
    end
  end
end
