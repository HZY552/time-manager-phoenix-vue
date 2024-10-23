defmodule TimeManager.Repo.Migrations.AddManagerIdToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :manager_id, references(:users, on_delete: :nilify_all)
    end

    create index(:users, [:manager_id])
  end
end
