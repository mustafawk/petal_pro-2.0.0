Mimic.copy(MyAppName.Notifications.UserMailer)
Mimic.copy(MyAppName.Billing.Providers.Stripe.Provider)
Mimic.copy(MyAppName.Billing.Providers.Stripe.Services.SyncSubscription)

ExUnit.start()
Ecto.Adapters.SQL.Sandbox.mode(MyAppName.Repo, :manual)
{:ok, _} = Application.ensure_all_started(:wallaby)
Application.put_env(:wallaby, :base_url, MyAppNameWeb.Endpoint.url())

"screenshots/*"
|> Path.wildcard()
|> Enum.each(&File.rm/1)
