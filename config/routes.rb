Rails.application.routes.draw do
  root "pokemon#index"
  get "/pokemon", to: "pokemon#index", as: "pokemon_index"
  get "/pokemon/:name", to: "pokemon#details", as: "pokemon_details"
end
