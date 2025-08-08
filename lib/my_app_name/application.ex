defmodule MyAppName.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      MyAppNameWeb.Telemetry,
      MyAppName.Repo,
      {DNSCluster, query: Application.get_env(:my_app_name, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: MyAppName.PubSub},
      MyAppNameWeb.Presence,
      {Task.Supervisor, name: MyAppName.BackgroundTask},
      # Start the Finch HTTP client for sending emails and Tesla
      {Finch, name: MyAppName.Finch},
      {Oban, Application.fetch_env!(:my_app_name, Oban)},
      # Start a worker by calling: MyAppName.Worker.start_link(arg)
      # {MyAppName.Worker, arg}
      # Start to serve requests, typically the last entry
      MyAppNameWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: MyAppName.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    MyAppNameWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
