defmodule TimeManagerWeb.ClocksController do
  use TimeManagerWeb, :controller

  alias TimeManager.Clock
  alias TimeManager.Clock.Clocks

  def index(conn, _params) do
    clocks = Clock.list_clocks()
    render(conn, :index, clocks_collection: clocks)
  end

  def new(conn, _params) do
    changeset = Clock.change_clocks(%Clocks{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"clocks" => clocks_params}) do
    case Clock.create_clocks(clocks_params) do
      {:ok, clocks} ->
        conn
        |> put_flash(:info, "Clocks created successfully.")
        |> redirect(to: ~p"/clocks/#{clocks}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    clocks = Clock.get_clocks!(id)
    render(conn, :show, clocks: clocks)
  end

  def edit(conn, %{"id" => id}) do
    clocks = Clock.get_clocks!(id)
    changeset = Clock.change_clocks(clocks)
    render(conn, :edit, clocks: clocks, changeset: changeset)
  end

  def update(conn, %{"id" => id, "clocks" => clocks_params}) do
    clocks = Clock.get_clocks!(id)

    case Clock.update_clocks(clocks, clocks_params) do
      {:ok, clocks} ->
        conn
        |> put_flash(:info, "Clocks updated successfully.")
        |> redirect(to: ~p"/clocks/#{clocks}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, clocks: clocks, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    clocks = Clock.get_clocks!(id)
    {:ok, _clocks} = Clock.delete_clocks(clocks)

    conn
    |> put_flash(:info, "Clocks deleted successfully.")
    |> redirect(to: ~p"/clocks")
  end
end
