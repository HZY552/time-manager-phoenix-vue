defmodule TimeManager.Repo.Migrations.CreateClocks do
  use Ecto.Migration

  def change do
    create table(:clocks) do
      add :name, :string

      timestamps(type: :utc_datetime)
    end
  end
end
