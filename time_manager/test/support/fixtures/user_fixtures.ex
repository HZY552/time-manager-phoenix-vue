defmodule TimeManager.UserFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `TimeManager.User` context.
  """

  @doc """
  Generate a users.
  """
  def users_fixture(attrs \\ %{}) do
    {:ok, users} =
      attrs
      |> Enum.into(%{
        name: "some name"
      })
      |> TimeManager.User.create_users()

    users
  end
end
