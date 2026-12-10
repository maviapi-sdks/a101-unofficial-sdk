# frozen_string_literal: true

# Unofficial A101 API client for Ruby.
# Not affiliated with A101. Endpoint reference: https://maviapi.com/apis/a101

require "json"
require "net/http"
require "uri"

module A101Sdk
  VERSION = "0.1.0"
  DEMO_KEY = "mvk_test_playground_5f3c1a8d"

  # An error status answered by the API.
  class ApiError < StandardError
    attr_reader :status, :code

    def initialize(status, code, message)
      super("#{status} #{code}: #{message}")
      @status = status
      @code = code
    end
  end

  class Client
    # With no api_key it uses the MAVIAPI_API_KEY environment variable, then the
    # shared demo key.
    def initialize(api_key: nil, base_url: nil, timeout: 120)
      given = ->(*values) { values.find { |value| value && !value.empty? } }
      @api_key = given.call(api_key, ENV["MAVIAPI_API_KEY"], DEMO_KEY)
      root = given.call(base_url, ENV["MAVIAPI_BASE_URL"], "https://api.maviapi.com")
      @base_url = root.sub(%r{/+\z}, "") + "/v1/sites/a101"
      @timeout = timeout
    end

    # All grocery categories of A101 Kapıda (fruit and vegetables, dairy, bakery,
    # drinks...), in the site's menu order. Each id or slug can be used as {category} in
    # /categories/{category}/products.
    #
    # Each successful request uses 5 credits.
    #
    # An answer is kept up to 6 hours and given again to the same request; `age` (or the
    # `Age` header) says how old it is. Send `max_age` in seconds for a younger one, or
    # `max_age=0` to read the site now.
    #
    # Parameters:
    #   q (string): only categories whose name or slug contains this text, case and
    #     Turkish accents ignored (e.g. "süt")
    #   limit (integer): Rows in one page, 1 to 200 (default 50)
    #   offset (integer): Rows to skip before the page starts (default 0)
    #   fields (string): Row fields to keep in a list answer, comma separated (at most
    #     50). A dot reaches into an object, or into each object of an array (venue.city).
    #     A name no row has is a 400 that lists the fields a row has
    #   cursor (string): pagination.next_cursor of the previous page, sent with the same
    #     other params: the next page of the same stored copy of the list, so a walk never
    #     skips or repeats a row when the cache refreshes or the site reorders. A cursor
    #     for other params is 400 invalid_cursor; a copy that is gone is 410
    #     cursor_expired (start again without cursor)
    #   max_age (integer): Serve a stored answer only when it was read at most this many
    #     seconds ago (0 to 86400); older, the site is read again. Without it a stored
    #     answer is served up to the operation's x-maviapi-stored-for seconds old. 0 is
    #     refresh=true. Any other value is 400 invalid_max_age
    def categories(**params)
      get("/categories", params, %w[])
    end

    # Every grocery product in an A101 Kapıda category or subcategory, in the site's own
    # order (by subcategory).
    #
    # Also returns how the input was resolved, the subcategories with their product
    # counts, and total (the site's full count).
    #
    # Each successful request uses 5 credits.
    #
    # An answer is kept up to 6 hours and given again to the same request; `age` (or the
    # `Age` header) says how old it is. Send `max_age` in seconds for a younger one, or
    # `max_age=0` to read the site now.
    #
    # Parameters:
    #   category (string, required): category id (C05), subcategory id (C0502), the slug
    #     from the category link (sut-urunleri-kahvaltilik, yogurt) or its Turkish name
    #     (Süt Ürünleri, Kahvaltılık)
    #   page (string): page of 50 products, 1 being the first; when given, page,
    #     page_size and pages are set. Leave it out to get the whole category
    #   limit (integer): Rows in one page, 1 to 200 (default 50)
    #   offset (integer): Rows to skip before the page starts (default 0)
    #   fields (string): Row fields to keep in a list answer, comma separated (at most
    #     50). A dot reaches into an object, or into each object of an array (venue.city).
    #     A name no row has is a 400 that lists the fields a row has
    #   cursor (string): pagination.next_cursor of the previous page, sent with the same
    #     other params: the next page of the same stored copy of the list, so a walk never
    #     skips or repeats a row when the cache refreshes or the site reorders. A cursor
    #     for other params is 400 invalid_cursor; a copy that is gone is 410
    #     cursor_expired (start again without cursor)
    #   max_age (integer): Serve a stored answer only when it was read at most this many
    #     seconds ago (0 to 86400); older, the site is read again. Without it a stored
    #     answer is served up to the operation's x-maviapi-stored-for seconds old. 0 is
    #     refresh=true. Any other value is 400 invalid_max_age
    def categories_products_by_category(**params)
      get("/categories/{category}/products", params, %w[category])
    end

    # One A101 Kapıda grocery product by its product id.
    #
    # Price and stock are those of the site's default store for visitors (store_id).
    #
    # Each successful request uses 5 credits.
    #
    # An answer is kept up to 6 hours and given again to the same request; `age` (or the
    # `Age` header) says how old it is. Send `max_age` in seconds for a younger one, or
    # `max_age=0` to read the site now.
    #
    # Parameters:
    #   id (string, required): A101 product id, the number after _p- in a product link
    #     (e.g. 12003088)
    #   max_age (integer): Serve a stored answer only when it was read at most this many
    #     seconds ago (0 to 86400); older, the site is read again. Without it a stored
    #     answer is served up to the operation's x-maviapi-stored-for seconds old. 0 is
    #     refresh=true. Any other value is 400 invalid_max_age
    def products_by_id(**params)
      get("/products/{id}", params, %w[id])
    end

    private

    def get(path, params, required)
      params = params.transform_keys(&:to_s)
      missing = required.find { |name| params[name].nil? }
      raise ArgumentError, "missing required parameter: #{missing}" if missing

      query = {}
      params.each do |name, value|
        next if value.nil?

        token = "{#{name}}"
        if path.include?(token)
          path = path.sub(token, URI.encode_www_form_component(value.to_s).gsub("+", "%20"))
        else
          query[name] = value.to_s
        end
      end
      uri = URI(@base_url + path)
      uri.query = URI.encode_www_form(query) unless query.empty?
      request = Net::HTTP::Get.new(uri)
      request["Authorization"] = "Bearer #{@api_key}"
      request["Accept"] = "application/json"
      request["User-Agent"] = "a101-unofficial-sdk/0.1.0 (ruby)"
      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https", read_timeout: @timeout) do |http|
        http.request(request)
      end
      data = begin
        JSON.parse(response.body.to_s)
      rescue JSON::ParserError
        nil
      end
      return data if response.is_a?(Net::HTTPSuccess)

      detail = data.is_a?(Hash) ? data : {}
      raise ApiError.new(response.code.to_i, detail["error"] || "http_error", detail["message"] || response.body.to_s[0, 200])
    end
  end
end
