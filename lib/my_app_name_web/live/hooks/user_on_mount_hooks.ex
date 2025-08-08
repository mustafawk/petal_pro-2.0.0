defmodule MyAppNameWeb.UserOnMountHooks do
  @moduledoc """
  This module houses on_mount hooks used by live views.
  Docs: https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html#on_mount/1
  """
  use MyAppNameWeb, :verified_routes

  import MyAppNameWeb.Gettext
  import Phoenix.Component
  import Phoenix.LiveView

  alias MyAppName.Accounts
  alias MyAppName.Accounts.Permissions
  alias MyAppName.Accounts.User
  alias MyAppName.Notifications

  def on_mount(:require_authenticated_user, _params, session, socket) do
    request_path = session["request_path"]

    socket =
      socket
      |> maybe_assign_user(session)
      |> maybe_subscribe_to_user_topics()
      |> maybe_read_relevant_user_notifications(request_path)

    if socket.assigns.current_user do
      MyAppNameWeb.Presence.track(self(), "users", socket.assigns.current_user.id, %{})
      {:cont, socket}
    else
      socket = put_flash(socket, :error, gettext("You must sign in to access this page."))
      {:halt, redirect(socket, to: ~p"/auth/sign-in")}
    end
  end

  def on_mount(:require_confirmed_user, _params, session, socket) do
    request_path = session["request_path"]

    socket =
      socket
      |> maybe_assign_user(session)
      |> maybe_subscribe_to_user_topics()
      |> maybe_read_relevant_user_notifications(request_path)

    if socket.assigns.current_user && socket.assigns.current_user.confirmed_at do
      MyAppNameWeb.Presence.track(self(), "users", socket.assigns.current_user.id, %{})
      {:cont, socket}
    else
      socket =
        put_flash(socket, :error, gettext("You must confirm your email to access this page."))

      {:halt, redirect(socket, to: ~p"/auth/sign-in")}
    end
  end

  def on_mount(:require_admin_user, _params, session, socket) do
    request_path = session["request_path"]

    socket =
      socket
      |> maybe_assign_user(session)
      |> maybe_subscribe_to_user_topics()
      |> maybe_read_relevant_user_notifications(request_path)

    if Permissions.can_access_admin_routes?(socket.assigns.current_user) do
      MyAppNameWeb.Presence.track(self(), "users", socket.assigns.current_user.id, %{})
      {:cont, socket}
    else
      {:halt, redirect(socket, to: "/")}
    end
  end

  def on_mount(:maybe_assign_user, _params, session, socket) do
    {:cont, socket |> maybe_assign_user(session) |> maybe_subscribe_to_user_topics()}
  end

  def on_mount(:redirect_if_user_is_authenticated, _params, session, socket) do
    socket = socket |> maybe_assign_user(session) |> maybe_subscribe_to_user_topics()

    if socket.assigns.current_user do
      {:halt, redirect(socket, to: "/")}
    else
      {:cont, socket}
    end
  end

  def on_mount(:assign_current_org, _params, _session, socket) do
    {:cont, maybe_assign_current_org(socket)}
  end

  defp maybe_subscribe_to_user_topics(%{assigns: %{current_user: %User{} = user}} = socket) do
    MyAppNameWeb.Endpoint.subscribe(Notifications.user_notifications_topic(user.id))
    socket
  end

  defp maybe_subscribe_to_user_topics(socket), do: socket

  # If the page we're loading is the destination for any unread user notifications, we mark them
  # as read when the page is loaded. This caters for reading notifications by clicking the item link,
  # and loading the relevant page by other means such that the user 'reads' them by looking anyway.
  defp maybe_read_relevant_user_notifications(
         %{assigns: %{current_user: %Accounts.User{} = current_user}} = socket,
         request_path
       )
       when is_binary(request_path) do
    Notifications.read_unread_user_notifications_for_path(current_user, request_path)
    socket
  end

  defp maybe_read_relevant_user_notifications(socket, _request_path), do: socket

  defp maybe_assign_user(socket, session) do
    assign_new(socket, :current_user, fn ->
      user = get_user(session["user_token"])

      maybe_assign_impersonator(user, session)
    end)
  end

  defp maybe_assign_impersonator(nil, _session), do: nil

  defp maybe_assign_impersonator(user, session) do
    if session["impersonator_user_id"] do
      impersonator_user = Accounts.get_user!(session["impersonator_user_id"])
      Map.put(user, :current_impersonator, impersonator_user)
    else
      user
    end
  end

  defp maybe_assign_current_org(%{assigns: %{current_user: current_user, current_org: current_org}} = socket) do
    assign(
      socket,
      :current_user,
      Accounts.preload_org_data(current_user, current_org)
    )
  end

  defp maybe_assign_current_org(socket), do: socket

  defp get_user(nil), do: nil
  defp get_user(token), do: Accounts.get_user_by_session_token(token)
end
