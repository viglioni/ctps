defmodule CtpsWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use CtpsWeb, :controller
      use CtpsWeb, :html

  The definitions below will be executed for every controller,
  component, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def static_paths, do: ~w(assets fonts images favicon.ico robots.txt)

  def router do
    quote do
      use Phoenix.Router, helpers: false

      # Import common connection and controller functions to use in pipelines
      import Plug.Conn
      import Phoenix.Controller
      import Phoenix.LiveView.Router
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  def controller do
    quote do
      use Phoenix.Controller, formats: [:html, :json]

      use Gettext, backend: CtpsWeb.Gettext

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  def live_view do
    quote do
      use Phoenix.LiveView

      unquote(live_view_helpers())

      unquote(html_helpers())
    end
  end

  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(live_view_helpers())

      unquote(html_helpers())
    end
  end

  def html do
    quote do
      use Phoenix.Component

      # Import convenience functions from controllers
      import Phoenix.Controller,
        only: [get_csrf_token: 0, view_module: 1, view_template: 1]

      # Include general helpers for rendering HTML
      unquote(html_helpers())
    end
  end

  defp html_helpers do
    quote do
      # Translation
      use Gettext, backend: CtpsWeb.Gettext

      # HTML escaping functionality
      import Phoenix.HTML
      # Core UI components
      import CtpsWeb.CoreComponents

      # Common modules used in templates
      alias Phoenix.LiveView.JS
      alias CtpsWeb.Layouts

      # Routes generation with the ~p sigil
      unquote(verified_routes())
    end
  end

  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: CtpsWeb.Endpoint,
        router: CtpsWeb.Router,
        statics: CtpsWeb.static_paths()
    end
  end

  def live_view_helpers do
    quote do
      @type socket :: Phoenix.LiveView.Socket.t()
      @type rendered :: Phoenix.LiveView.Rendered.t()

      @doc """
      Monad-aware `assign`.

      Works on both a `socket` (LiveView mount/handle_*) and a plain
      `assigns` map (function components), matching `Phoenix.Component.assign/3`.

      On `{:ok, value}`, the unwrapped value is assigned under `key`.
      On `%Shared.ErrorM{}`, the error is prepended to the `:errorM` list
      so the view can render it.

      ## Examples

          socket
          |> assignM(classes: Classes.list(), bgs: Backgrounds.list())

          socket |> assignM(:user, Users.get_one(id))

          # inside a function component:
          assigns |> assignM(:skills, Skills.list_for(bg))
      """
      @spec assignM(socket() | map(), keyword(Shared.Monad.m(any()))) :: socket() | map()
      def assignM(container, pairs) when is_list(pairs) do
        Enum.reduce(pairs, container, fn {key, monad}, acc ->
          assignM(acc, key, monad)
        end)
      end

      @spec assignM(socket() | map(), atom(), Shared.Monad.m(any())) :: socket() | map()
      def assignM(container, key, {:ok, value}), do: assign(container, key, value)

      def assignM(container, _key, %Shared.ErrorM{} = error) do
        errors = fetch_assigns(container)[:errorM] || []
        assign(container, errorM: [error | errors])
      end

      defp fetch_assigns(%Phoenix.LiveView.Socket{assigns: a}), do: a
      defp fetch_assigns(a) when is_map(a), do: a
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/live_view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
