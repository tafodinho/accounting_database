Rails.application.routes.draw do
  post 'webhooks/stripe', to: 'webhooks#stripe'

  devise_for :users do 
    get "signup", to: "devise/registrations#new"
    get "login", to: "devise/sessions#new"
    get "logout", to: "devise/sessions#destroy"
  end

  authenticate :user do
    mount Motor::Admin => '/dashboard'
    resources :subscriptions, only: [:new, :create]
  end

  resources :cash_flows
  resources :balance_sheets
  resources :auditor_reports
  resources :profit_and_loss_accounts
  resources :director_reports
  resources :companies
  resources :financial_statement_imports, only: [:new, :create]
  get 'companies/import', to: redirect('/financial_statement_imports/new')
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  #  root "devise/sessions#new"
  root to: redirect('/dashboard')
end
