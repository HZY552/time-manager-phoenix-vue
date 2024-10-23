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

    belongs_to :manager, TimeManager.Accounts.User
    has_many :managed_users, TimeManager.Accounts.User, foreign_key: :manager_id

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :user_name, :email, :password, :role, :manager_id])
    |> foreign_key_constraint(:id, name: "workingtimes_user_id_fkey", message: "User has associated working times and cannot be deleted.")
    |> validate_required([:user_name, :email, :password, :role])  # 密码字段必需，因为它直接存储哈希
    |> foreign_key_constraint(:manager_id, name: "users_manager_id_fkey", message: "Selected manager does not exist.")
    |> validate_length(:user_name, min: 3, max: 50)
    |> validate_length(:password, min: 6, max: 255)
    |> validate_length(:email, min: 1, max: 50)
    |> validate_manager_role()
    |> validate_admin_no_manager()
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

  defp validate_manager_role(changeset) do
    role = get_field(changeset, :role)
    manager_id = get_change(changeset, :manager_id)

    if role == :manager && !is_nil(manager_id) do
      add_error(changeset, :manager_id, "A manager cannot have a manager")
    else
      changeset
    end
  end

  defp validate_admin_no_manager(changeset) do
    role = get_field(changeset, :role)
    manager_id = get_field(changeset, :manager_id)

    if role == :admin && !is_nil(manager_id) do
      add_error(changeset, :manager_id, "An admin cannot have a manager")
    else
      changeset
    end
  end
<<<<<<< HEAD

=======
>>>>>>> cb2a7fa91ba373b25bd1efb0bd6d554ce2d24d63
end
