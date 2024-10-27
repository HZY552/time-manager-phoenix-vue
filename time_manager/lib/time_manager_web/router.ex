defmodule TimeManagerWeb.Router do
  use TimeManagerWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {TimeManagerWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug :fetch_session
  end

  pipeline :auth do
    plug TimeManagerWeb.Plugs.Authenticate
  end

  scope "/", TimeManagerWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  scope "/api", TimeManagerWeb do

    pipe_through :api

    post "/users", UserController, :create
    post "/login", SessionController, :login
    get "/check_user", SessionController, :check_login

    pipe_through [:auth]

    resources "/users", UserController, except: [:new, :edit]

    # Routes pour le model clock
    get "/clocks/:user_id", ClockController, :show
    post "/clocks/:user_id", ClockController, :create
    get "/clocks_id/:id", ClockController, :show


    # Routes pour le model workingtime
    get "/workingtimes", WorkingtimeController, :index
    get "/workingtimes/:userID/:id", WorkingtimeController, :show
    get "/workingtimes/:userID", WorkingtimeController, :get_workingtime_by_id
    post "/workingtimes/:userID", WorkingtimeController, :create
    put "/workingtimes/:id", WorkingtimeController, :update
    delete "/workingtimes/:id", WorkingtimeController, :delete
  end

  if Application.compile_env(:time_manager, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: TimeManagerWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
