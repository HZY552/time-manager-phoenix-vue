defmodule TimeManager.Clock.Clocks do

  use Ecto.Schema
  import Ecto.Changeset


  schema "clocks" do
    field :time, :naive_datetime
    field :status, :boolean

    # Associations
    belongs_to :user, TimeManager.Accounts

    timestamps()
  end

  @doc false
  def changeset(clock, attrs) do
    clock
    |> cast(attrs, [:time, :status, :user_id])
    |> validate_required([:time, :status, :user_id])
    |> validate_inclusion(:status, [true, false])
    |> validate_length(:time, min: 1, max: 255)
    |> validate_length(:status, min: 1, max: 255)
  end
end
