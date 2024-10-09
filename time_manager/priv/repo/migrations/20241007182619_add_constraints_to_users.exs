defmodule TimeManager.Repo.Migrations.AddConstraintsToUsers do
  use Ecto.Migration

  def change do

    if !column_exists?(:users, :email) do
      alter table(:users) do
        add :email, :string
      end
    end

    alter table(:users) do
      modify :first_name, :string, null: true
      modify :last_name, :string, null: true
      modify :user_name, :string, null: false, size: 50
      modify :email, :string, null: false, size: 50
      modify :password, :string, null: false, size: 100
    end


  end

  defp column_exists?(table, column) do
    query = """
    SELECT column_name
    FROM information_schema.columns
    WHERE table_name = '#{table}' AND column_name = '#{column}'
    """
    result = Ecto.Adapters.SQL.query!(TimeManager.Repo, query, [])
    result.num_rows > 0
  end
end





  

