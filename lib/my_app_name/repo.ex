defmodule MyAppName.Repo do
  use Ecto.Repo,
    otp_app: :my_app_name,
    adapter: Ecto.Adapters.Postgres

  use MyAppName.Extensions.Ecto.RepoExt
end
