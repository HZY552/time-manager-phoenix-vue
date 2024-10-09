defmodule TimeManagerWeb.ClockController do
  use TimeManagerWeb, :controller

  alias TimeManager.TimeTracking
  alias TimeManager.TimeTracking.Clock

  action_fallback TimeManagerWeb.FallbackController

  def show(conn, %{"user_id" => user_id}) do
    clocks = TimeTracking.get_clocks_by_user(String.to_integer(user_id))
    case clocks do
      [] ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "No clocks found for user with ID #{user_id}"})
      _ ->
        render(conn, :index, clocks: clocks)
    end
  end


  def create(conn, %{"user_id" => user_id, "clock" => clock_params}) do
    user_id = String.to_integer(user_id)

    case TimeTracking.create_clock_for_user(user_id, clock_params) do
      {:ok, clock} ->
        clock = TimeManager.Repo.preload(clock, :user)
        conn
        |> put_status(:created)
        |> json(clock)

      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)  # Code 422 pour indiquer une erreur de validation
        |> json(%{errors: changeset_errors(changeset)})
    end
  end

  # Fonction pour formater les erreurs du changeset
  defp changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end


  def show(conn, %{"id" => id}) do
    clock = TimeTracking.get_clock!(id)
    render(conn, :show, clock: clock)
  end

  def update(conn, %{"id" => id, "clock" => clock_params}) do
    clock = TimeTracking.get_clock!(id)

    with {:ok, %Clock{} = clock} <- TimeTracking.update_clock(clock, clock_params) do
      render(conn, :show, clock: clock)
    end
  end

  def delete(conn, %{"id" => id}) do
    clock = TimeTracking.get_clock!(id)

    with {:ok, %Clock{}} <- TimeTracking.delete_clock(clock) do
      send_resp(conn, :no_content, "")
    end
  end
end


#   def create(conn, %{"user_id" => user_id, "clock" => clock_params}) do
#     user_id = String.to_integer(user_id)

#     case TimeTracking.create_clock_for_user(user_id, clock_params) do
#       {:ok, clock} ->
#         clock = TimeManager.Repo.preload(clock, :user)
#         conn
#         |> put_status(:created)
#         |> json(clock)

#       {:error, %Ecto.Changeset{} = changeset} ->
#         conn
#         |> put_status(:unprocessable_entity)
#         |> json(%{errors: changeset})
#     end
#   end
