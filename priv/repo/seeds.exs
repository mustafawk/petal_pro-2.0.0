# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     MyAppName.Repo.insert!(%MyAppName.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.
alias MyAppName.Accounts.User
alias MyAppName.Accounts.UserSeeder
alias MyAppName.Accounts.UserToken
alias MyAppName.Accounts.UserTOTP
alias MyAppName.Logs.Log
alias MyAppName.Orgs.Invitation
alias MyAppName.Orgs.Membership
alias MyAppName.Orgs.Org
alias MyAppName.Orgs.OrgSeeder

if Mix.env() == :dev do
  MyAppName.Repo.delete_all(Log)
  MyAppName.Repo.delete_all(UserTOTP)
  MyAppName.Repo.delete_all(Invitation)
  MyAppName.Repo.delete_all(Membership)
  MyAppName.Repo.delete_all(Org)
  MyAppName.Repo.delete_all(UserToken)
  MyAppName.Repo.delete_all(User)

  admin = UserSeeder.admin()

  normal_user =
    UserSeeder.normal_user(%{
      email: "user@example.com",
      name: "Sarah Cunningham",
      password: "password",
      confirmed_at: Timex.to_naive_datetime(DateTime.utc_now())
    })

  UserSeeder.fake_subscription(normal_user)

  org = OrgSeeder.random_org(admin)
  MyAppName.Orgs.create_invitation(org, %{email: normal_user.email})

  UserSeeder.random_users(20)
end
