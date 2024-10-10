defmodule TimeManager.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :first_name, :string
    field :last_name, :string
    field :user_name, :string
    field :email, :string
    field :password, :string
    field :role, Ecto.Enum, values: [:admin, :user, :manager]

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :user_name, :email, :password, :role])
    |> validate_required([:user_name, :email, :password, :role])
    |> validate_length(:user_name, min: 3, max: 50)
    |> validate_length(:password, min: 1, max: 255)
    |> validate_length(:email, min: 1, max: 50)
    |> validate_inclusion(:role, [:admin, :user, :manager])
  end
end