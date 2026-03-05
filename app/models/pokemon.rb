require "net/http"
require "json"

class Pokemon
  BASE_URL = "https://pokeapi.co/api/v2"

  attr_accessor :name, :id, :types, :sprite, :height, :weight, :abilities, :stats, :base_experience

  def initialize(attrs = {})
    attrs.each { |k, v| send("#{k}=", v) if respond_to?("#{k}=") }
  end

  # fetch a list of pokemon filtered by type
  def self.fetch_by_type(type_name)
    url = URI("#{BASE_URL}/type/#{type_name.downcase}")
    response = get_json(url)
    return [] if response.nil?

    # grab up to 20 results
    entries = response["pokemon"].first(20)
    entries.map do |entry|
      name = entry["pokemon"]["name"]
      fetch_basic(name)
    end.compact
  end

  # fetch minimal info for index table
  def self.fetch_basic(name)
    url = URI("#{BASE_URL}/pokemon/#{name}")
    data = get_json(url)
    return nil if data.nil?

    new(
      name: data["name"],
      id:   data["id"],
      types: data["types"].map { |t| t["type"]["name"] },
      sprite: data["sprites"]["front_default"],
      height: data["height"],
      weight: data["weight"]
    )
  end

  # fetch full details for details page
  def self.fetch_details(name)
    url = URI("#{BASE_URL}/pokemon/#{name.downcase}")
    data = get_json(url)
    return nil if data.nil?

    new(
      name:            data["name"],
      id:              data["id"],
      types:           data["types"].map { |t| t["type"]["name"] },
      sprite:          data["sprites"]["other"]["official-artwork"]["front_default"] ||
                       data["sprites"]["front_default"],
      height:          data["height"],
      weight:          data["weight"],
      base_experience: data["base_experience"],
      abilities:       data["abilities"].map { |a| a["ability"]["name"] },
      stats:           data["stats"].map { |s| { name: s["stat"]["name"], value: s["base_stat"] } }
    )
  end

  # returns list of valid type names for the dropdown
  def self.all_types
    url = URI("#{BASE_URL}/type")
    data = get_json(url)
    return [] if data.nil?
    # filter out weird shadow/unknown types
    data["results"].map { |t| t["name"] }.reject { |t| %w[shadow unknown].include?(t) }
  end

  private

  def self.get_json(url)
    response = Net::HTTP.get_response(url)
    return nil unless response.is_a?(Net::HTTPSuccess)
    JSON.parse(response.body)
  rescue StandardError
    nil
  end
end
