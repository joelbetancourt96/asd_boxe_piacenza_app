Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Mount letter_opener_web for development
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  get "signup", to: "registrations#new", as: :signup
  post "signup", to: "registrations#create"

  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  # Defines the root path route ("/")
  root "static_pages#home"
  get "chi-siamo", to: "aboutus#index", as: :aboutus
  get "corsi", to: "courses#index", as: :courses
  get "notizie", to: "news#index", as: :news
  get "contatti", to: "contacts#index", as: :contactus
  post "contatti", to: "contacts#create", as: :contactus_create

  get "privacy-policy", to: "static_pages#privacy_policy", as: :privacy_policy
  get "cookie-policy", to: "static_pages#cookie_policy", as: :cookie_policy

  resources :boxers, only: [ :index, :new, :create, :edit, :update ]

  namespace :admin do
    root to: "settings#show"
    get "impostazioni", to: "settings#show", as: :settings
    get "impostazioni/corsi", to: "settings#courses", as: :settings_courses
    get "impostazioni/notizie", to: "settings#news", as: :settings_news
    get "impostazioni/dati-palestra", to: "gym_infos#show", as: :settings_gym_info
    get "impostazioni/dati-palestra/modifica", to: "gym_infos#edit", as: :edit_settings_gym_info
    patch "impostazioni/dati-palestra", to: "gym_infos#update"
    resources :courses, only: [ :new, :create, :edit, :update, :destroy ], path: "corsi"
    resources :news_posts, only: [ :new, :create, :edit, :update, :destroy ], path: "notizie"
    patch "impostazioni/pugili/:id/visibilita", to: "boxers#update_visibility", as: :boxer_visibility
    patch "impostazioni/pugili/:id/record-visibilita", to: "boxers#update_record_visibility", as: :boxer_record_visibility
    delete "impostazioni/pugili/:id", to: "boxers#destroy", as: :boxer
  end
end
