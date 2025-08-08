defmodule MyAppNameWeb.TodoLive.Index do
  @moduledoc false
  use MyAppNameWeb, :live_view

  import MyAppNameWeb.CoreComponents
  alias MyAppName.Todos
  alias MyAppName.Todos.Todo

  @impl true
  def mount(_params, _session, socket) do
    {:ok, stream(socket, :todos, Todos.list_todos())}
  end

  def render(assigns) do
    ~H"""
    <.header>
      <.link patch={~p"/todos/new"}>
        <.button>New Todo</.button>
      </.link>
    </.header>

    <.table
      id="todos"
      rows={@streams.todos}
     row_click={fn {_id, todo} -> JS.navigate(~p"/todos/#{todo.id}") end}
    >
      <:col :let={{_id, todo}} label="Title">
        <%= todo.title %>
      </:col>
      <:col :let={{_id, todo}} label="Done">
        <%= if todo.done, do: "✅", else: "❌" %>
      </:col>
    </.table>

    <%= if @live_action == :new do %>
      <.modal id="todo-modal">
        <.live_component
         module={MyAppNameWeb.TodoLive.FormComponent}
          id="new"
          title="New Todo"
          action={@live_action}
          todo={@todo}
          navigate={~p"/todos"}
        />
     </.modal>
    <% end %>
    """
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  def handle_params(%{"id" => id}, _uri, socket) when socket.assigns.live_action in [:edit, :show] do
    todo = Todos.get_todo!(id)
    {:noreply, assign(socket, :todo, todo)}
  end

  def handle_params(_params, _uri, socket) do
    {:noreply,
    socket
    |> assign(:todo, %Todos.Todo{})  # This is important
     |> assign(:page_title, "New Todo")}
  end

  @impl true
def handle_params(params, _url, socket) do
    case socket.assigns.live_action do
      :edit ->
        todo = Todos.get_todo!(params["id"])

       {:noreply,
        socket
        |> assign(:page_title, "Edit Todo")
        |> assign(:todo, todo)
        |> assign(:navigate, ~p"/todos")}

      :new ->
        {:noreply,
         socket
         |> assign(:page_title, "New Todo")
         |> assign(:todo, %MyAppName.Todos.Todo{}) # use your actual Todo struct
         |> assign(:navigate, ~p"/todos")}

      :index ->
        {:noreply,
        socket
        |> assign(:page_title, "Listing Todos")
         |> assign(:todo, nil)
         |> assign(:navigate, ~p"/todos")}
    end
  end


  defp apply_action(socket, :edit, %{"id" => id}) do
    socket
    |> assign(:page_title, "Edit Todo")
    |> assign(:todo, Todos.get_todo!(id))
  end

  defp apply_action(socket, :new, _params) do
    socket
    |> assign(:page_title, "New Todo")
    |> assign(:todo, %Todo{})
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing Todos")
    |> assign(:todo, nil)
  end

  @impl true
  def handle_info({MyAppNameWeb.TodoLive.FormComponent, {:saved, todo}}, socket) do
    {:noreply, stream_insert(socket, :todos, todo)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    todo = Todos.get_todo!(id)
    {:ok, _} = Todos.delete_todo(todo)

    {:noreply, stream_delete(socket, :todos, todo)}
  end

  def handle_event("toggle_done", %{"id" => id}, socket) do
    todo = Todos.get_todo!(id)
    {:ok, _updated} = Todos.update_todo(todo, %{done: !todo.done})
    todos = Todos.list_todos()
    {:noreply, assign(socket, :todos, todos)}
  end

  def handle_event("toggle_done", %{"id" => id}, socket) do
    todo = MyAppName.Todos.get_todo!(id)
    {:ok, updated_todo} = MyAppName.Todos.update_todo(todo, %{done: !todo.done})

    {:noreply, stream_insert(socket, :todos, updated_todo)}
  end


end
