defmodule TimeManager.WorkingTimeFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `TimeManager.WorkingTime` context.
  """

  @doc """
  Generate a workingtime.
  """
  def workingtime_fixture(attrs \\ %{}) do
    {:ok, workingtime} =
      attrs
      |> Enum.into(%{
        end: ~N[2024-10-07 07:51:00],
        start: ~N[2024-10-07 07:51:00]
      })
      |> TimeManager.WorkingTime.create_workingtime()

    workingtime
  end
end
