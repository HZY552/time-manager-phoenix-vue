defmodule TimeManagerWeb.UserJSON do
  alias TimeManager.Accounts.User

  def index(%{users: users}) do
    %{data: for(user <- users, do: user_to_map(user))}
  end

  def show(%{user: user}) do
    %{data: user_to_map(user)}
  end

  defp user_to_map(%User{id: id, first_name: first_name, last_name: last_name, email: email, password: password, user_name: user_name, role: role}) do
    %{
      id: id,
      first_name: first_name,
      last_name: last_name,
      user_name: user_name,
      email: email,
      password: password,
      role: role
    }
  end

  def error(%{message: message}) do
    %{error: message}
  end
end
