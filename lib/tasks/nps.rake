namespace :nps do
  desc "Import all parks and alerts from NPS API"
  task import: :environment do
    service = NpsApiService.new

    puts "Starting NPS data import..."
    puts "=" * 50

    result = service.import_all

    puts "=" * 50
    puts "Import complete!"
    puts "Parks imported: #{result[:parks]}"
    puts "Alerts imported: #{result[:alerts]}"
    puts "=" * 50
  rescue => e
    puts "Error during import: #{e.message}"
    exit 1
  end

  namespace :import do
    desc "Import only parks from NPS API"
    task parks: :environment do
      service = NpsApiService.new

      puts "Starting parks import..."
      puts "=" * 50

      count = service.import_parks

      puts "=" * 50
      puts "Import complete!"
      puts "Parks imported: #{count}"
      puts "=" * 50
    rescue => e
      puts "Error during parks import: #{e.message}"
      exit 1
    end

    desc "Import only alerts from NPS API"
    task alerts: :environment do
      service = NpsApiService.new

      puts "Starting alerts import..."
      puts "=" * 50

      count = service.import_alerts

      puts "=" * 50
      puts "Import complete!"
      puts "Alerts imported: #{count}"
      puts "=" * 50
    rescue => e
      puts "Error during alerts import: #{e.message}"
      exit 1
    end
  end

  desc "Clean up old alerts (older than 30 days)"
  task cleanup_old_alerts: :environment do
    puts "Cleaning up old alerts..."

    old_alerts = Alert.where("last_indexed_date < ?", 30.days.ago)
    count = old_alerts.count

    old_alerts.destroy_all

    puts "Deleted #{count} old alerts"
  end
end
