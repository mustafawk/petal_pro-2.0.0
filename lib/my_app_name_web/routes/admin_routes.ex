defmodule MyAppNameWeb.AdminRoutes do
  @moduledoc false
  import Phoenix.LiveDashboard.Router

  defmacro __using__(_) do
    quote do
      scope "/admin", MyAppNameWeb do
        pipe_through [:browser, :authenticated, :require_admin_user]

        live_dashboard "/server",
          metrics: MyAppNameWeb.Telemetry,
          ecto_repos: [MyAppName.Repo],
          ecto_psql_extras_options: [long_running_queries: [threshold: "200 milliseconds"]]

        live_session :require_admin_user,
          on_mount: [
            {MyAppNameWeb.UserOnMountHooks, :require_admin_user}
          ] do
          live "/dashboard", AdminDashboardLive, :index
          live "/users", AdminUserLive.Index, :index
          live "/users/new", AdminUserLive.Index, :new
          live "/users/:user_id/edit", AdminUserLive.Index, :edit
          live "/users/:user_id", AdminUserLive.Show, :show
          live "/users/:user_id/show/edit", AdminUserLive.Show, :edit

          live "/orgs", AdminOrgLive.Index, :index
          live "/orgs/new", AdminOrgLive.Index, :new
          live "/orgs/:slug/edit", AdminOrgLive.Index, :edit
          live "/orgs/:slug", AdminOrgLive.Show, :show
          live "/orgs/:slug/show/edit", AdminOrgLive.Show, :edit

          live "/logs", LogsLive, :index
          live "/jobs", AdminJobsLive
          live "/subscriptions", AdminSubscriptionsLive
        end
      end
    end
  end
end
