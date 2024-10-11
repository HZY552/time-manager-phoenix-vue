defmodule TimeManagerWeb.UserController do

  use TimeManagerWeb, :controller

  alias TimeManager.Accounts
  alias TimeManager.Accounts.User

  action_fallback TimeManagerWeb.FallbackController

  def index(conn, params) do
    users = case params do
      %{"email" => email, "username" => username} ->
        Accounts.get_users_by_email_and_username(email, username)
      _ ->
        Accounts.list_users()
    end

    conn
    |> put_view(TimeManagerWeb.UserJSON)
    |> render("index.json", users: users)
  end

  def show(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    conn
    |> put_view(TimeManagerWeb.UserJSON)
    |> render("show.json", user: user)
  end

  def create(conn, %{"user" => user_params}) do
    case Accounts.create_user(user_params) do
      {:ok, user} ->
        conn
        |> put_status(:created)
        |> render("show.json", user: user)
      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> render(TimeManagerWeb.UserJSON, "error.json", %{message: "Unable to create user"})
    end
  end

  def update(conn, %{"id" => id, "user" => user_params}) do
    user = Accounts.get_user!(id)

    with {:ok, %User{} = user} <- Accounts.update_user(user, user_params) do
      conn
      |> put_view(TimeManagerWeb.UserJSON)
      |> render("show.json", user: user)
    end
  end

  def get_email_by_id(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)
    conn
    |> put_view(TimeManagerWeb.UserJSON)
    |> render("show.json", user: user)
  end
end
