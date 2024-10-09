defmodule TimeManagerWeb.WorkingtimeController do
  use TimeManagerWeb, :controller

  alias TimeManager.WorkingTime
  alias TimeManager.WorkingTime.Workingtime
  alias TimeManager.Repo


  action_fallback TimeManagerWeb.FallbackController

  defp translate_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      # Utilisation d'une fonction de traduction pour rendre l'erreur plus lisible
      # msg peut être "can't be blank", ou d'autres messages d'erreurs par défaut d'Ecto
      # opts peut contenir des informations comme `validation: :required`
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end



  def index(conn, _params) do
    workingtimes = WorkingTime.list_workingtimes()
    render(conn, :index, workingtimes: workingtimes)
  end



  def create(conn, %{"userID" => user_id, "working_time" => working_time_params}) do
    # Ajoute l'user_id dans les paramètres de working_time
    working_time_params = Map.put(working_time_params, "user_id", user_id)

    changeset = Workingtime.changeset(%Workingtime{}, working_time_params)

    case Repo.insert(changeset) do
      {:ok, _working_time} ->
        conn
        |> put_status(:created)
        |> json(%{message: "Working time created successfully"})

      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: translate_errors(changeset)})

    end
  end

  def show(conn, %{"id" => id}) do
    workingtime = WorkingTime.get_workingtime!(id)
    render(conn, :show, workingtime: workingtime)
  end

  def update(conn, %{"id" => id, "working_time" => workingtime_params}) do
    workingtime = WorkingTime.get_workingtime!(id)

    with {:ok, %Workingtime{} = workingtime} <- WorkingTime.update_workingtime(workingtime, workingtime_params) do
      render(conn, :show, workingtime: workingtime)
    else
      {:error, changeset} -> 
        conn
        |> put_status(:unprocessable_entity)
        |> render(TimeManagerWeb.WorkingtimeJSON, "error.json", changeset: changeset)
    end
  end


  def delete(conn, %{"id" => id}) do
    workingtime = WorkingTime.get_workingtime!(id)

    with {:ok, %Workingtime{}} <- WorkingTime.delete_workingtime(workingtime) do
      send_resp(conn, :no_content, "")
    end
  end


  # get WorkingTime by user_id

  def get_workingtime_by_id(conn, %{"userID" => user_id, "start" => start, "end" => end_time}) do
    # Logique pour récupérer les workingtimes par user_id et plage de temps
    # Exemple de logique à ajouter ici
    workingtimes = WorkingTime.get_workingtimes_by_user_and_time_range(user_id, start, end_time)
    render(conn, :index, workingtimes: workingtimes)
  end




  def get_workingtime_by_id(conn, %{"userID" => user_id}) do
    workingtimes = WorkingTime.get_workingtimes_by_user(user_id)
    render(conn, :index, workingtimes: workingtimes)
  end








end
