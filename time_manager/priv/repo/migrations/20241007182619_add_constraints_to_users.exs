defmodule TimeManager.Repo.Migrations.AddConstraintsToUsers do
  use Ecto.Migration

  def change do

    alter table(:users) do
      add :email, :string
    end

    alter table(:users) do
      modify :first_name, :string, null: true
      modify :last_name, :string, null: true
      modify :user_name, :string, null: false, size: 50
      modify :email, :string, null: false, size: 50
      modify :password, :string, null: false, size: 100
    end

  end
end
