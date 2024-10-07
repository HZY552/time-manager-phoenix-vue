defmodule TimeManagerWeb.UserJSON do
  alias TimeManager.Accounts.User

  def index(%{users: users}) do
    %{data: for(user <- users, do: user_to_map(user))}
  end

  def show(%{user: user}) do
    %{data: user_to_map(user)}
  end

  defp user_to_map(%User{id: id, first_name: first_name, last_name: last_name}) do
    %{
      id: id,
      first_name: first_name,
      last_name: last_name
    }
  end
end
