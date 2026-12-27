# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  get "livez", to: "api/v1/health#liveness", defaults: { format: :json }
  get "readyz", to: "api/v1/health#show", defaults: { format: :json }

  root to: "api/v1/health#index", defaults: { format: :json }

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      get "ping", to: proc {
        payload = {
          data: { status: "ok", timestamp: Time.current.iso8601 },
          meta: {}
        }.to_json
        [ 200, { "Content-Type" => "application/json" }, [ payload ] ]
      }

      get "health", to: "health#show"
      get "health/liveness", to: "health#liveness"

      resources :stamps, only: [ :index, :show ], param: :slug
      resources :stamp_categories, only: [ :index ]

      resources :inspirations, only: [ :index, :show ], param: :slug

      resources :special_dates, only: [ :index, :show ], param: :slug do
        collection do
          get :upcoming
        end
      end

      resources :letters, only: [ :index, :show, :create, :update, :destroy ] do
        match "predictions", to: "letter_predictions#update", via: [ :post, :patch, :put ]
        post :open, on: :member
        scope module: :letters do
          resource :archive, only: [ :create ]
          resource :restore, only: [ :create ]
        end
      end

      resources :shared_letters, only: [ :show ], param: :token do
        post :open, on: :member
      end

      resource :session, only: [ :destroy ] do
        get :me
      end
      resources :sessions, only: [ :create, :show ], param: :token do
        collection do
          get :me
        end
      end
      delete "sessions", to: "sessions#destroy"

      resources :registrations, only: [ :create ]
      resources :password_resets, only: [ :create, :update ], param: :token
      resources :oauth_authorizations, only: [ :create ]
      resources :oauth_callbacks, only: [ :create ]

      resource :account, only: [ :update, :destroy ] do
        scope module: :accounts do
          resource :email_confirmation, only: [ :show ], path: "confirm_email", defaults: { format: :json }
          resource :password, only: [ :update ]
          resources :identities, only: [ :index, :create, :destroy ], param: :provider
        end
      end
    end
  end

  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  mount GoodJob::Engine => "/good_job", constraints: ->(request) { request.session[:current_user_email].present? }

  # Catch-all route to return 404 JSON error contract for unmatched routes
  match "*path", to: "api/v1/base#route_not_found", via: :all, defaults: { format: :json }
end
