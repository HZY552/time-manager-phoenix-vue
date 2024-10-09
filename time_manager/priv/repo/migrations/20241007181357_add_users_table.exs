defmodule TimeManager.Repo.Migrations.AddUserNameToUsers do
  use Ecto.Migration

  def change do
    if !column_exists?(:users, :user_name) do
      alter table(:users) do
        add :user_name, :string
      end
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
