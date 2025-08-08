defmodule MyAppNameWeb.CheckConfigPlug do
  @moduledoc false
  use Phoenix.Controller

  import Plug.Conn

  def init(options), do: options

  def call(conn, opts) do
    if MyAppName.config(opts[:config_key]) do
      conn
    else
      conn
      |> redirect(to: opts[:else])
      |> halt()
    end
  end
end
