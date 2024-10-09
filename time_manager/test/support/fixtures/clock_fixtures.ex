defmodule TimeManager.ClockFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `TimeManager.Clock` context.
  """

  @doc """
  Generate a clocks.
  """
  def clocks_fixture(attrs \\ %{}) do
    {:ok, clocks} =
      attrs
      |> Enum.into(%{
        name: "some name"
      })
      |> TimeManager.Clock.create_clocks()

    clocks
  end
end
