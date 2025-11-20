require "net/http"
require "uri"
require "json"
require "openssl"

class NpsApiService
  BASE_URL = "https://developer.nps.gov/api/v1"

  def initialize(api_key: nil)
    @api_key = api_key || ENV["NPS_API_KEY"] || Rails.application.credentials.nps_api_key
    raise "NPS API key not configured" if @api_key.blank?
  end

  def import_parks
    Rails.logger.info "Starting parks import from NPS API..."
    parks_count = 0
    start_index = 0
    limit = 50

    loop do
      response = fetch_parks(start: start_index, limit: limit)
      parks_data = response["data"]

      break if parks_data.blank?

      parks_data.each do |park_data|
        import_park(park_data)
        parks_count += 1
      end

      Rails.logger.info "Imported #{parks_count} parks so far..."

      # Check if we've fetched all parks
      total = response["total"].to_i
      break if start_index + limit >= total

      start_index += limit
    end

    Rails.logger.info "Finished importing #{parks_count} parks"
    parks_count
  end

  def import_alerts
    Rails.logger.info "Starting alerts import from NPS API..."
    alerts_count = 0
    start_index = 0
    limit = 50

    loop do
      response = fetch_alerts(start: start_index, limit: limit)
      alerts_data = response["data"]

      break if alerts_data.blank?

      alerts_data.each do |alert_data|
        import_alert(alert_data)
        alerts_count += 1
      end

      Rails.logger.info "Imported #{alerts_count} alerts so far..."

      # Check if we've fetched all alerts
      total = response["total"].to_i
      break if start_index + limit >= total

      start_index += limit
    end

    Rails.logger.info "Finished importing #{alerts_count} alerts"
    alerts_count
  end

  def import_all
    parks_count = import_parks
    alerts_count = import_alerts
    { parks: parks_count, alerts: alerts_count }
  end

  private

  def fetch_parks(start: 0, limit: 50)
    uri = URI("#{BASE_URL}/parks")
    params = { api_key: @api_key, start: start, limit: limit }
    uri.query = URI.encode_www_form(params)

    response = make_request(uri)
    handle_response(response)
  end

  def fetch_alerts(start: 0, limit: 50)
    uri = URI("#{BASE_URL}/alerts")
    params = { api_key: @api_key, start: start, limit: limit }
    uri.query = URI.encode_www_form(params)

    response = make_request(uri)
    handle_response(response)
  end

  def make_request(uri)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true

    # Note: In development, SSL verification may fail due to certificate issues
    # In production, ensure proper SSL certificates are configured
    http.verify_mode = OpenSSL::SSL::VERIFY_NONE if Rails.env.development?

    request = Net::HTTP::Get.new(uri)
    http.request(request)
  end

  def handle_response(response)
    unless response.is_a?(Net::HTTPSuccess)
      raise "NPS API request failed: #{response.code} #{response.message}"
    end

    JSON.parse(response.body)
  rescue JSON::ParserError => e
    raise "Failed to parse NPS API response: #{e.message}"
  end

  def import_park(park_data)
    # Extract properties to store in JSON column
    properties = {
      activities: park_data["activities"],
      topics: park_data["topics"],
      addresses: park_data["addresses"],
      operating_hours: park_data["operatingHours"],
      contacts: park_data["contacts"],
      entrance_fees: park_data["entranceFees"],
      entrance_passes: park_data["entrancePasses"],
      fees: park_data["fees"],
      images: park_data["images"],
      weather_info: park_data["weatherInfo"],
      directions_info: park_data["directionsInfo"],
      directions_url: park_data["directionsUrl"],
      park_url: park_data["url"]
    }

    # Parse coordinates
    lat_long = park_data["latLong"]
    latitude, longitude = parse_lat_long(lat_long)

    # Parse established date
    established_date = parse_date(park_data["established"])

    # Upsert park record
    park = Park.find_or_initialize_by(code: park_data["parkCode"])
    park.assign_attributes(
      name: park_data["name"],
      full_name: park_data["fullName"],
      states: park_data["states"],
      designation: park_data["designation"],
      latitude: latitude,
      longitude: longitude,
      description: park_data["description"],
      established_date: established_date,
      properties: properties
    )

    if park.save
      Rails.logger.debug "Imported park: #{park.code} - #{park.name}"
    else
      Rails.logger.error "Failed to import park #{park_data['parkCode']}: #{park.errors.full_messages.join(', ')}"
    end
  end

  def import_alert(alert_data)
    park_code = alert_data["parkCode"]
    nps_id = alert_data["id"]

    # Skip if park doesn't exist
    park = Park.find_by(code: park_code)
    unless park
      Rails.logger.warn "Skipping alert for unknown park: #{park_code}"
      return
    end

    # Parse last indexed date
    last_indexed_date = parse_datetime(alert_data["lastIndexedDate"])

    # Extract properties
    properties = {
      related_road_events: alert_data["relatedRoadEvents"]
    }

    # Create or update alert using NPS ID for uniqueness
    alert = Alert.find_or_initialize_by(nps_id: nps_id)

    alert.assign_attributes(
      park: park,
      park_code: park_code,
      title: alert_data["title"],
      category: alert_data["category"],
      url: alert_data["url"],
      description: alert_data["description"],
      last_indexed_date: last_indexed_date,
      properties: properties
    )

    if alert.save
      Rails.logger.debug "Imported alert: #{alert.title}"
    else
      Rails.logger.error "Failed to import alert: #{alert.errors.full_messages.join(', ')}"
    end
  end

  def parse_lat_long(lat_long_str)
    return [ nil, nil ] if lat_long_str.blank?

    # Format: "lat:41.41793858, long:-122.1936174"
    parts = lat_long_str.split(",").map(&:strip)
    lat = parts[0]&.split(":")&.last&.to_f
    long = parts[1]&.split(":")&.last&.to_f

    [ lat, long ]
  end

  def parse_date(date_str)
    return nil if date_str.blank?
    Date.parse(date_str)
  rescue ArgumentError
    nil
  end

  def parse_datetime(datetime_str)
    return nil if datetime_str.blank?
    DateTime.parse(datetime_str)
  rescue ArgumentError
    nil
  end
end
