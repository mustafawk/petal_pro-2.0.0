defmodule MyAppName.Todos.Todo do
  @moduledoc false
  use Ecto.Schema

  import Ecto.Changeset
  alias MyAppName.Todos.Todo
  alias MyAppName.Repo



  schema "todos" do
  field :title, :string
  field :description, :string
  field :done, :boolean, default: false
  timestamps(type: :utc_datetime)

  end
    def update_todo(%Todo{} = todo, attrs) do
    todo
    |> Todo.changeset(attrs)
    |> Repo.update()
  end


  @doc false
  def changeset(todo, attrs) do
    todo
    |> cast(attrs, [:title, :done])
    |> validate_required([:title, :done])
  end
end
