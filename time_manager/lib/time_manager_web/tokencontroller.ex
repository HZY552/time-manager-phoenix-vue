defmodule TimeManagerWeb.Token do
  use Joken.Config  # config

  def generate_user_token(claims) do
    Joken.generate_and_sign!(claims)
  end

  def verify_and_validate_token(token) do
    Joken.verify_and_validate(token)
  end
end