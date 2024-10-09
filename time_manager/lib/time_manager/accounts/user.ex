defmodule TimeManager.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :first_name, :string
    field :last_name, :string
    field :user_name, :string
    field :email, :string
    field :password, :string

    has_many :clocks, TimeManager.Clock
    has_many :workingtimes, TimeManager.Workingtime
    
    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :user_name, :email, :password])
    |> validate_required([:user_name, :email, :password])
    |> validate_length(:user_name, min: 3, max: 50)
    |> validate_length(:password, min: 1, max: 255)
    |> validate_length(:email, min: 1, max: 50)
  end
end