defmodule TimeManagerWeb.UserController do
  import Plug.Conn
  use TimeManagerWeb, :controller

  alias TimeManager.Accounts
  alias TimeManager.Accounts.User
  alias TimeManagerWeb.Token

  action_fallback TimeManagerWeb.FallbackController

  def index(conn, params) do
    IO.puts("Entered show function")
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

  def show(conn, _params) do
    case get_authorization_token(conn) do
      {:ok, token} ->
        IO.inspect(token, label: "Received Token")
        case TimeManagerWeb.Token.get_user_id_from_token(token) do
          {:ok, user_id} ->
            user = Accounts.get_user!(user_id)

            conn
            |> put_view(TimeManagerWeb.UserJSON)
            |> render("show.json", user: user)

          {:error, reason} ->
            conn
            |> put_status(:unauthorized)
            |> json(%{error: reason})
            |> halt()
        end

      {:error, _reason} ->
        conn
        |> put_status(:unauthorized)
        |> json(%{error: "Authorization token missing or invalid"})
        |> halt()
    end
  end

  defp get_authorization_token(conn) do
    # 确保 cookies 被提取
    conn = fetch_cookies(conn)

    # 从 cookies 中获取名为 "token" 的 cookie
    case conn.cookies["token"] do
      nil ->
        {:error, "Token is missing from cookies"}
      token ->
        {:ok, token}
    end
  end

  def create(conn, %{"user" => user_params}) do
    case Accounts.create_user(user_params) do
      {:ok, user} ->
        conn
        |> put_status(:created)
        |> render("show.json", user: user)
      {:error, changeset} ->
        IO.inspect(changeset.errors, label: "Validation Errors")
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

  def delete(conn, %{"id" => id}) do
    user = Accounts.get_user!(id)

    case Accounts.delete_user(user) do
      {:ok, _user} ->
        conn
        |> put_status(:ok)
        |> json(%{message: "User deleted successfully"})

      {:error, %Ecto.Changeset{errors: errors}} ->

        error_messages = Enum.map(errors, fn {field, {message, _}} ->
          "#{field}: #{message}"
        end)

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{message: "Cannot delete user. There are associated working times.", errors: error_messages})
    end
  end
end
