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

  def delete_user(%User{} = user) do
    Repo.delete(user)
  end
end
