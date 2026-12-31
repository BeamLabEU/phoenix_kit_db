defmodule PhoenixKitDb.Web.IndexLive do
  @moduledoc """
  Admin DB index — lists all tables with stats.

  Subscribes to `phoenix_kit_db:all` for live updates; debounces refreshes
  so the page doesn't hammer the DB on busy systems.
  """

  use PhoenixKitWeb, :live_view
  use Gettext, backend: PhoenixKitDb.Gettext

  alias PhoenixKit.Utils.Pagination
  alias PhoenixKitDb
  alias PhoenixKitDb.Listener
  alias PhoenixKitDb.Paths

  require Logger

  @refresh_debounce_ms 2000

  # The table list and the stats are loaded in `handle_params/3` only. Both
  # callbacks run on the dead render and again on the connected one, so loading
  # either here as well would double the queries.
  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Listener.subscribe_all()
    end

    socket =
      socket
      |> assign(:page_title, gettext("DB"))
      |> assign(:refresh_scheduled, false)

    {:ok, socket}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    page = Pagination.parse_page(params["page"])
    search = params["search"] || ""

    tables = PhoenixKitDb.list_tables(%{page: page, search: search})

    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:tables, tables)
     |> assign(:stats, PhoenixKitDb.database_stats())}
  end

  @impl true
  def handle_event("search", %{"search" => value}, socket) do
    {:noreply, push_patch(socket, to: build_path(socket, %{search: value, page: 1}))}
  end

  @impl true
  def handle_event("change_page", %{"page" => page}, socket) do
    {:noreply, push_patch(socket, to: build_path(socket, %{page: page}))}
  end

  @impl true
  def handle_info({:table_changed, _schema, _table, _operation, _row_id}, socket) do
    {:noreply, schedule_debounced_refresh(socket)}
  end

  @impl true
  def handle_info(:debounced_refresh, socket) do
    socket = assign(socket, :refresh_scheduled, false)

    tables =
      PhoenixKitDb.list_tables(%{
        page: socket.assigns.tables.page,
        search: socket.assigns.search
      })

    socket =
      socket
      |> assign(:tables, tables)
      |> assign(:stats, PhoenixKitDb.database_stats())

    {:noreply, socket}
  end

  # Defensive catch-all so a stray PubSub broadcast or OTP message can't
  # crash this LiveView with a FunctionClauseError. Logs at :debug to
  # stay observable in dev but quiet in prod.
  @impl true
  def handle_info(msg, socket) do
    Logger.debug("[#{inspect(__MODULE__)}] Unhandled info: #{inspect(msg)}")
    {:noreply, socket}
  end

  defp schedule_debounced_refresh(socket) do
    if socket.assigns[:refresh_scheduled] do
      socket
    else
      Process.send_after(self(), :debounced_refresh, @refresh_debounce_ms)
      assign(socket, :refresh_scheduled, true)
    end
  end

  defp build_path(socket, overrides) do
    overrides = Map.new(overrides, fn {k, v} -> {to_string(k), v} end)

    params =
      %{
        "search" => socket.assigns.search,
        "page" => socket.assigns.tables.page
      }
      |> Map.merge(overrides)
      |> Enum.reject(fn {key, value} ->
        value in [nil, ""] or (key == "page" and value in [1, "1"])
      end)
      |> Map.new()

    base = Paths.index()

    if map_size(params) == 0 do
      base
    else
      base <> "?" <> URI.encode_query(params)
    end
  end
end
