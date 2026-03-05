class PokemonController < ApplicationController
  # index action - requires a type param to filter results
  def index
    @types = Pokemon.all_types
    @selected_type = params[:type].presence || "fire" # default type

    @pokemon_list = Pokemon.fetch_by_type(@selected_type)

    # show error message if type is invalid or API fails
    if @pokemon_list.empty?
      flash.now[:alert] = "Could not load Pokemon for type '#{@selected_type}'. Please try another type."
    end
  end

  # details action - shows full info for one pokemon
  def details
    @pokemon = Pokemon.fetch_details(params[:name])

    if @pokemon.nil?
      redirect_to pokemon_index_path, alert: "Pokemon '#{params[:name]}' not found."
    end
  end
end
