alias MyAppName.Accounts
alias MyAppName.Accounts.User
alias MyAppName.Accounts.UserQuery
alias MyAppName.Accounts.UserSeeder
alias MyAppName.Billing.Customers
alias MyAppName.Billing.Customers.Customer
alias MyAppName.Billing.Plans
alias MyAppName.Billing.Subscriptions
alias MyAppName.Billing.Subscriptions.Subscription
alias MyAppName.Logs
alias MyAppName.Logs.Log
alias MyAppName.MailBluster
alias MyAppName.Notifications.UserMailer
alias MyAppName.Notifications.UserNotifier
alias MyAppName.Orgs
alias MyAppName.Orgs.Invitation
alias MyAppName.Orgs.Membership
alias MyAppName.Repo
alias MyAppName.Slack

# Don't cut off inspects with "..."
IEx.configure(inspect: [limit: :infinity])

# Allow copy to clipboard
# eg:
#    iex(1)> Phoenix.Router.routes(MyAppNameWeb.Router) |> Helpers.copy
#    :ok
defmodule Helpers do
  @moduledoc false
  def copy(term) do
    text =
      if is_binary(term) do
        term
      else
        inspect(term, limit: :infinity, pretty: true)
      end

    port = Port.open({:spawn, "pbcopy"}, [])
    true = Port.command(port, text)
    true = Port.close(port)

    :ok
  end
end
