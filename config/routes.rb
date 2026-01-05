Rails.application.routes.draw do
  mount Rswag::Api::Engine => "/api-docs"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # OAuth2 token endpoint
  post "oauth/v2/token", to: "oauth/token#create"

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  namespace :api do
    get "annotations/:entry", to: "annotations#index", constraints: { entry: /\d+/ }, as: :annotations_for_entry
    post "annotations/:entry", to: "annotations#create", constraints: { entry: /\d+/ }
    put "annotations/:annotation", to: "annotations#update", constraints: { annotation: /\w+/ }
    delete "annotations/:annotation", to: "annotations#destroy", constraints: { annotation: /\w+/ }

    get "config", to: "config#show"

    resources :entries, only: [ :index, :create, :show, :update, :destroy ] do
      member do
        get "export/:format", to: "entries#export", constraints: { format: /xml|json|txt|csv|pdf|epub|mobi/ }
        patch "reload", to: "entries#reload"
        get "tags", to: "entries#tags"
        post "tags", to: "entries#add_tags"
        delete "tags/:tag_id", to: "entries#remove_tag", constraints: { tag_id: /\d+/ }
      end
      collection do
        get "exists", to: "entries#exists"
        delete "list", to: "entries#delete_list"
        post "lists", to: "entries#create_list"
        delete "tags/list", to: "entries#delete_tags_list"
        post "tags/lists", to: "entries#add_tags_list"
      end
    end

    get "search", to: "search#index"

    delete "tag/label", to: "tags#delete_by_label"
    resources :tags, only: [ :index, :destroy ] do
      collection do
        delete "label", to: "tags#delete_by_labels"
      end
    end

    get "taggingrule/export", to: "tagging_rules#export"

    get "user", to: "users#show"
    put "user", to: "users#create"

    get "version", to: "information#version"
    get "info", to: "information#info"
  end

  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  resources :entries, only: [ :index, :show, :update, :destroy ] do
    member do
      post "tags", to: "entries#add_tags", as: :add_tags
      delete "tags/:tag_id", to: "entries#remove_tag", as: :remove_tag
      post "annotations", to: "entries#create_annotation", as: :create_annotation
      patch "annotations/:annotation_id", to: "entries#update_annotation", as: :update_annotation
      delete "annotations/:annotation_id", to: "entries#destroy_annotation", as: :destroy_annotation
    end
    collection do
      post "bulk_tags", to: "entries#bulk_add_tags"
      delete "bulk_tags", to: "entries#bulk_remove_tags"
      post "import", to: "entries#import"
    end
  end

  root "entries#index"
end
