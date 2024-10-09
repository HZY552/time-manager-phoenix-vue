defmodule TimeManager.TimeTracking.WorkingTime do
  use Ecto.Schema
  import Ecto.Changeset

  schema "working_times" do
    field :start_time, :naive_datetime
    field :end_time, :naive_datetime
    belongs_to :user, TimeManager.Accounts.User

    timestamps()
  end

  @doc false
  def changeset(working_time, attrs) do
    working_time
    |> cast(attrs, [:start_time, :end_time])
    |> validate_required([:start_time, :end_time])
    |> assoc_constraint(:user)
  end
end
