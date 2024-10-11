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
    |> validate_required([:start, :end])
    |> validate_length(:start, min: 1, max: 255)
    |> validate_length(:end, min: 1, max: 255)
    |> foreign_key_constraint(:user_id, name: "working_times_user_id_fkey")
  end
end
