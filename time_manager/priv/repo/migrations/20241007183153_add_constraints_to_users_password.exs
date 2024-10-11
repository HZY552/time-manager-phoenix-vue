defmodule TimeManager.Repo.Migrations.AddConstraintsToUsersPassword do
  use Ecto.Migration

  def change do
    alter table(:users) do
      modify :password, :string, size: 255
    end
  end
end

