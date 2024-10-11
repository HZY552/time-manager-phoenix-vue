defmodule TimeManager.Repo.Migrations.DropWorkingTimesTable do
  use Ecto.Migration

  def change do
    drop_if_exists index(:working_times, [:user_id])
    drop_if_exists table(:working_times)
  end
end
