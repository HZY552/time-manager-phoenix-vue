defmodule TimeManager.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset
  alias Bcrypt

  schema "users" do
    field :first_name, :string
    field :last_name, :string
    field :user_name, :string
    field :email, :string
    field :password, :string
    field :role, Ecto.Enum, values: [:admin, :user, :manager]

    belongs_to :manager, TimeManager.Accounts.User
    has_many :managed_users, TimeManager.Accounts.User, foreign_key: :manager_id

    timestamps()
  end

  def changeset(user, attrs) do
    user
    |> cast(attrs, [:first_name, :last_name, :user_name, :email, :password, :role, :manager_id])
    |> foreign_key_constraint(:id, name: "workingtimes_user_id_fkey", message: "User has associated working times and cannot be deleted.")
    |> validate_required([:user_name, :email, :password, :role])
    |> foreign_key_constraint(:manager_id, name: "users_manager_id_fkey", message: "Selected manager does not exist.")
    |> validate_length(:user_name, min: 3, max: 50)
    |> validate_length(:password, min: 6, max: 255)
    |> validate_length(:email, min: 1, max: 50)
    |> validate_manager_hierarchy()
    |> validate_admin_no_manager()
    |> hash_password()
  end

  defp hash_password(changeset) do
    case get_change(changeset, :password) do
      nil -> changeset
      password ->
        put_change(changeset, :password, Bcrypt.hash_pwd_salt(password))
    end
  end

  defp validate_manager_hierarchy(changeset) do
    case get_field(changeset, :role) do
      :manager ->
        manager_id = get_field(changeset, :manager_id)
        case manager_id do
          nil ->
            changeset
          _ ->
            # Validate that the assigned manager exists and is also a manager or admin
            validate_manager_role(changeset, manager_id)
        end
      _ -> changeset
    end
  end

  defp validate_manager_role(changeset, manager_id) do
    manager = TimeManager.Repo.get(TimeManager.Accounts.User, manager_id)

    case manager do
      nil ->
        add_error(changeset, :manager_id, "Manager does not exist")
      %{role: role} when role in [:manager, :admin] ->
        changeset
      _ ->
        add_error(changeset, :manager_id, "Manager must have manager or admin role")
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
end
