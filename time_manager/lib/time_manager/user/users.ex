defmodule TimeManager.User.Users do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :username, :string
    field :email, :string


    
    has_many :clocks, TimeManager.Clock
    has_many :workingtimes, TimeManager.Workingtime

    timestamps(type: :utc_datetime)

  end

  @doc false
  def changeset(users, attrs) do
    users
    |> cast(attrs, [:name])
    |> validate_required([:username, :email])
    |> unique_constraint(:email)
  end
end
