defmodule MyAppName.Repo.Migrations.AddDoneToTodos do
  use Ecto.Migration

  def change do

  end
  def change do
    alter table(:todos) do
      add :done, :boolean, default: false
    end
  end
end
