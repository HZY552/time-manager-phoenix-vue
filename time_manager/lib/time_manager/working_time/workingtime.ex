defmodule TimeManager.WorkingTime.Workingtime do
  use Ecto.Schema
  import Ecto.Changeset

  schema "working_times" do
    field :start, :naive_datetime
    field :end, :naive_datetime
    
    

    belongs_to :user, TimeManager.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(workingtime, attrs) do
    workingtime
    |> cast(attrs, [:start, :end, :user_id])
    |> validate_required([:start, :end, :user_id])
    |> cast(attrs, [:start, :end, :user_id])
    |> validate_required([:start, :end])
    |> validate_length(:start, min: 1, max: 255)
    |> validate_length(:end, min: 1, max: 255)
    |> assoc_constraint(:user)
  end
end
