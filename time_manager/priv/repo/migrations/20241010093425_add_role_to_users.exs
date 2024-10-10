defmodule TimeManager.Repo.Migrations.AddRoleToUsers do
  use Ecto.Migration

  @roles ["admin", "user", "manager"]

  def change do
    alter table(:users) do
      add :role, :string, null: false, default: "user"
    end

    create constraint(:users, :valid_role, check: "role IN ('admin', 'user', 'manager')")
  end
end
