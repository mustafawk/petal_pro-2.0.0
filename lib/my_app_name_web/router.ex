defmodule MyAppNameWeb.Router do
  use MyAppNameWeb, :router

  import MyAppNameWeb.OrgPlugs
  import MyAppNameWeb.SubscriptionPlugs
  import MyAppNameWeb.UserAuth

  alias MyAppNameWeb.OnboardingPlug

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, {MyAppNameWeb.Layouts, :root}
    plug :protect_from_forgery

    plug :put_secure_browser_headers, %{
      "content-security-policy" =>
        ContentSecurityPolicy.serialize(struct(ContentSecurityPolicy.Policy, MyAppName.config(:content_security_policy)))
    }

    plug :fetch_current_user
    plug :fetch_impersonator_user
    plug :kick_user_if_suspended_or_deleted
    plug MyAppNameWeb.PutUserSocketTokenPlug
    plug MyAppNameWeb.SetLocalePlug, gettext: MyAppNameWeb.Gettext
  end

  pipeline :public_layout do
    plug :put_layout, html: {MyAppNameWeb.Layouts, :public}
  end

  pipeline :authenticated do
    plug MyAppNameWeb.PutSessionRequestPathPlug
    plug :require_authenticated_user
    plug OnboardingPlug
    plug :assign_org_data
  end

  pipeline :subscribed_entity do
    plug :subscribed_entity_only
  end

  pipeline :subscribed_org do
    plug :subscribed_org_only
  end

  pipeline :subscribed_user do
    plug :subscribed_user_only
  end

  # Public routes
  scope "/", MyAppNameWeb do
    pipe_through [:browser, :public_layout]

    # Add public controller routes here
    get "/", PageController, :landing_page
    get "/privacy", PageController, :privacy
    get "/license", PageController, :license

    live_session :public, layout: {MyAppNameWeb.Layouts, :public} do
        live "/", TodoLive.Index, :index
      live "/new", TodoLive.Index, :new
      live "/:id/edit", TodoLive.Index, :edit
      live "/todos", TodoLive.Index, :index
      live "/todos/new", TodoLive.Index, :new
      live "/todos/:id/edit", TodoLive.Index, :edit
      live "/:id", TodoLive.Show, :show
      live "/todos/:id", TodoLive.Show, :show
      live "/todos/:id/edit", TodoLive.Show, :edit
      live "/todos", TodoLive.Index, :index
      live "/todos/new", TodoLive.Index, :new



    end
  end

  scope "/todos", MyAppNameWeb do
    pipe_through [:browser, :public_layout]

  end

  # App routes - for signed in and confirmed users only
  scope "/app", MyAppNameWeb do
    pipe_through [:browser, :authenticated]

    # Add controller authenticated routes here
    put "/users/settings/update-password", UserSettingsController, :update_password
    get "/users/settings/confirm-email/:token", UserSettingsController, :confirm_email
    get "/users/totp", UserTOTPController, :new
    post "/users/totp", UserTOTPController, :create

    live_session :authenticated,
      on_mount: [
        {MyAppNameWeb.UserOnMountHooks, :require_authenticated_user},
        {MyAppNameWeb.OrgOnMountHooks, :assign_org_data},
        {MyAppNameWeb.UserOnMountHooks, :assign_current_org},
        {MyAppNameWeb.SubscriptionPlugs, :subscribed_entity}


      ] do
      # Add live authenticated routes here

      use MyAppNameWeb.BillingRoutes

      live "/", DashboardLive
      live "/users/onboarding", UserOnboardingLive
      live "/users/edit-profile", EditProfileLive
      live "/users/edit-email", EditEmailLive
      live "/users/change-password", EditPasswordLive
      live "/users/edit-notifications", EditNotificationsLive
      live "/users/org-invitations", UserOrgInvitationsLive
      live "/users/two-factor-authentication", EditTotpLive

      live "/orgs", OrgsLive, :index
      live "/orgs/new", OrgsLive, :new

      scope "/org/:org_slug" do
        live "/", OrgDashboardLive
        live "/edit", EditOrgLive
        live "/team", OrgTeamLive, :index
        live "/team/invite", OrgTeamLive, :invite
        live "/team/memberships/:id/edit", OrgTeamLive, :edit_membership
      end
    end
  end

  if MyAppName.config(:impersonation_enabled?) do
    use MyAppNameWeb.AuthImpersonationRoutes
  end

  scope "/" do
    use MyAppNameWeb.AuthRoutes
    use MyAppNameWeb.SubscriptionRoutes
    use MyAppNameWeb.MailblusterRoutes
    use MyAppNameWeb.AdminRoutes
    use MyAppNameApi.Routes

    # DevRoutes must always be last
    use MyAppNameWeb.DevRoutes
  end
end
