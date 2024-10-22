defmodule TimeManager.WorkingTime do
  import Ecto.Query
  alias TimeManager.Repo
  alias TimeManager.WorkingTime.Workingtime

  def list_workingtimes do
    Repo.all(Workingtime)
  end


  def get_workingtime!(id), do: Repo.get!(Workingtime, id)

  def create_workingtime(attrs \\ %{}) do
    %Workingtime{}
    |> Workingtime.changeset(attrs)
    |> Repo.insert()
  end



  def update_workingtime(%Workingtime{} = workingtime, attrs) do
    workingtime
    |> Workingtime.changeset(attrs)
    |> Repo.update()
  end

   def delete_workingtime(%Workingtime{} = workingtime) do
    Repo.delete(workingtime)
   end

   def get_workingtimes_by_user_and_time_range(user_id, start, end_time) do
    from(w in Workingtime,
      where: w.user_id == ^user_id and w.start >= ^start and w.end <= ^end_time
    )
    |> Repo.all()
  end

    def get_workingtimes_by_user(user_id) do
    from(w in Workingtime, where: w.user_id == ^user_id)
    |> Repo.all()
    end

    def get_users_by_workingtime(start_time, end_time) do
      from(u in User,
        join: wt in assoc(u, :workingtimes),
        where: wt.start >= ^start_time and wt.end <= ^end_time,
        select: u
      )
      |> Repo.all()
    end



end
