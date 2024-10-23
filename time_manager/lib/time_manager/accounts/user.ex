defmodule TimeManager.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset
  alias Bcrypt

  schema "users" do
    field :first_name, :string
    field :last_name, :string
    field :user_name, :string
    field :email, :string
    field :password, :string  # 直接存储哈希后的密码
    field :role, Ecto.Enum, values: [:admin, :user, :manager]

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :user_name, :email, :password, :role])
    |> foreign_key_constraint(:id, name: "workingtimes_user_id_fkey", message: "User has associated working times and cannot be deleted.")
    |> validate_required([:user_name, :email, :password, :role])  # 密码字段必需，因为它直接存储哈希
    |> validate_length(:user_name, min: 3, max: 50)
    |> validate_length(:password, min: 6, max: 255)
    |> validate_length(:email, min: 1, max: 50)
    |> hash_password()
  end

  defp hash_password(changeset) do
    case get_change(changeset, :password) do
      nil -> changeset  # 没有修改密码时不做处理
      password ->
        # 对密码进行哈希处理，并直接存储在 password 字段中
        put_change(changeset, :password, Bcrypt.hash_pwd_salt(password))
    end
  end
end
