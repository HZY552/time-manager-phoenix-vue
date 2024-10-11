defmodule TimeManager.Accounts do
  import Ecto.Query, warn: false

  alias TimeManager.Repo
  alias TimeManager.Accounts.User

  def list_users do
    Repo.all(User)
  end

  def get_user!(id), do: Repo.get!(User, id)

  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  def authenticate_user(email, password) do
    user = Repo.one(from u in User, where: u.email == ^email)

    if user && Argon2.verify_pass(password, user.password) do
      {:ok, user}
    else
      :error
    end
  end

  def get_users_by_email_and_username(email, username) do
    query =
      from u in User,
           where: u.email == ^email and u.user_name == ^username

    Repo.all(query)
  end

  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  def delete_user(user) do
    try do
      Repo.delete(user)
    rescue
      Ecto.ConstraintError ->
        changeset = Ecto.Changeset.add_error(%Ecto.Changeset{}, :base, "User has associated working times and cannot be deleted.")
        {:error, changeset}
    end
  end
end
