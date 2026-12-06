Rails.application.routes.draw do
  get '/admin' => 'admin/dashboard#index', as: :admin
  namespace :admin do
    resources :ip_blocks
    resources :network_events, except: [:new, :create]
    resources :hosts, only: [:show]
    resources :rules
    resources :statuses, only: [:index, :show, :destroy]
    resources :domains, only: [:index, :show], constraints: { id: /[^\/]+/ }
    resources :accounts, only: [:index] do
      collection do
        get :different_domains
        get :custom_domains
      end
    end
    resources :users, except: [:new, :create]
  end
  require 'sidekiq/web'
  mount Sidekiq::Web => '/sidekiq', :constraints => AdminConstraint.new

  resources :rules, only: [:index]
  resources :users
  resources :accounts, only: [:index, :new, :create, :show, :edit, :update] do
    member do
      post :follow
      post :block
      post :unblock
    end
  end
  constraints(username_with_domain: /[^\/]+/) do
    get '/@:username_with_domain', to: 'accounts#show', as: :social_account
  end
  resources :statuses, only: [:index, :show, :create] do
    member do
      post :boost
      post :unboost
      get :replies
      get :translate
      get :history
    end
    collection do
      get :private_mentions
      get :mentions
    end
  end
  resources :follows, only: [:destroy]
  resources :likes, only: [:create, :index, :show, :destroy] do
    collection do
      get :received
    end
  end
  resources :sessions
  resources :searches, only: [:new, :create]
  resources :authorizations, only: [:index, :show]
  resources :access_tokens, only: [:destroy]
  resources :notifications, only: [:index]
  resources :quote_authorizations, only: [:show]

  namespace :api do
    namespace :v1 do
      namespace :timelines do
        resource :public, only: [:show], controller: :public
      end
    end
    namespace :v2 do
      resource :instance, only: [:show]
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  #
  get '/following' => 'accounts#following', as: :following
  get '/followers' => 'accounts#followers', as: :followers

  get '/.well-known/webfinger' => 'users#webfinger', as: :webfinger
  get '/.well-known/nodeinfo' => 'well_known/nodeinfo#index', as: :nodeinfo
  get '/.well-known/host-meta' => 'well_known/host_meta#show', as: :host_meta
  get '/nodeinfo/2.0' => 'well_known/nodeinfo#show', as: :nodeinfo_schema
  get '/actor/:id' => 'users#actor', as: :actor, id: /[^\/]+?/, constraints: { format: /(xml|rss)/ }
  post '/actor/:id/inbox' => 'accounts#inbox', as: :inbox, id: /[^\/]+/
  get '/actor/:id/outbox' => 'accounts#outbox', as: :outbox, id: /[^\/]+/
  get '/actor/:id/followers' => 'users#followers', as: :api_followers, id: /[^\/]+/
  get '/actor/:id/following' => 'users#following', as: :api_following, id: /[^\/]+/

  get '/activities/:id' => 'users#activity', as: :activity

  get '/token' => 'access_tokens#validate', as: :validate
  post '/token' => 'access_tokens#create', as: :token
  # Defines the root path route ("/")
  # root "articles#index"
  resources :authorizations, only: :create
  get '/auth' => 'authorizations#new', as: :auth
  post '/auth' => 'access_tokens#profile_url', as: :profile_url
  get '/signup' => 'users#new', as: :signup
  get '/login' => 'sessions#new', as: :login
  get '/logout' => 'sessions#destroy', as: :logout
  root 'statuses#index'

  get '/authorize_interaction' => 'intents#follow'
  get '/intents/like' => 'intents#like'
  post "/csp-violation-report-endpoint", to: "csp_violation_reports#create"
end
