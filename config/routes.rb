Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  # Frontend Web Interface
  root 'web/books#index'
  
  namespace :api do
    namespace :v1 do
      resources :books, only: [:index, :show, :create, :destroy] do
        collection do
          post :search
        end
      end
    end
  end

  # Health check endpoint
  get '/health', to: proc { [200, {}, ['OK']] }
end
