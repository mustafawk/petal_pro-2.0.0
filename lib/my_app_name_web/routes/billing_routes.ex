defmodule MyAppNameWeb.BillingRoutes do
  @moduledoc false
  defmacro __using__(_) do
    quote do
      # :subscribe menu item is in MyAppNameWeb.Menus
      live "/billing", BillingLive, :user
      live "/subscribe/success", SubscribeSuccessLive, :user
      live "/subscribe", SubscribeLive, :user
      get "/checkout/:plan_id", SubscribeController, :checkout

      scope "/org/:org_slug" do
        # :org_subscribe menu item is in MyAppNameWeb.OrgLayoutComponent
        live "/billing", BillingLive, :org
        live "/subscribe/success", SubscribeSuccessLive, :org
        live "/subscribe", SubscribeLive, :org
        get "/checkout/:plan_id", SubscribeController, :checkout
      end
    end
  end
end
