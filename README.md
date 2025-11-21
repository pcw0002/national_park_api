# National Parks API Service

A Rails API service that provides information about U.S. National Parks. Data is sourced from the [National Park Service API](https://www.nps.gov/subjects/developer/api-documentation.htm) and exposed through a versioned RESTful JSON API.

**Built with:** Ruby 3.4.7, Rails 8.1.1 (API-only), SQLite 3

## Quick Start

### 1. Prerequisites

- Ruby 3.4.7
- Bundler
- SQLite 3

### 2. Install Dependencies

```bash
bundle install
```

### 3. Configure NPS API Key

Get a free API key from: https://www.nps.gov/subjects/developer/get-started.htm

Then create a `.env` file in the project root:

```bash
# .env
NPS_API_KEY=your_api_key_here
```

### 4. Set Up Database

```bash
bin/rails db:setup
```

### 5. Import Data from NPS API

```bash
bin/rails nps:import
```

This will import ~474 parks and ~630 alerts.

### 6. Start the Server

```bash
bin/rails server
```

The API will be available at `http://localhost:3000`

## API Endpoints

All endpoints are under `/api/v1/` and return JSON.

### Parks

**`GET /api/v1/parks`**
- Returns paginated list of parks (20 per page)
- Query parameter: `?state=CA` to filter by state
- Example: `curl http://localhost:3000/api/v1/parks?state=CA`

**`GET /api/v1/parks/:code`**
- Returns details for a single park by its unique code
- Example: `curl http://localhost:3000/api/v1/parks/yose`

**`GET /api/v1/parks/:code/alerts`**
- Returns active alerts for a specific park (last 30 days)
- Example: `curl http://localhost:3000/api/v1/parks/yose/alerts`

### Statistics

**`GET /api/v1/stats`**
- Quick statistics (overview, top states, alert categories)
- Optimized for speed (~2-3 queries)
- Example: `curl http://localhost:3000/api/v1/stats`

**`GET /api/v1/stats/detailed`**
- Comprehensive statistics with detailed breakdowns
- Includes geography, alert analytics, park designations, data coverage
- Example: `curl http://localhost:3000/api/v1/stats/detailed`

### Interactive Documentation

Visit **[http://localhost:3000/docs](http://localhost:3000/docs)** for Swagger UI documentation where you can explore and test all endpoints interactively.

## Additional Information

### Data Models

**Park** - Identified by unique `code` field (e.g., "yose" for Yosemite)
- Includes `properties` JSON column for flexible data storage (activities, images, fees, etc.)
- Associated with multiple alerts

**Alert** - Identified by unique `nps_id` (UUID from NPS API)
- Belongs to a park
- Includes `properties` JSON column for related data
- "Active" alerts are those indexed within the last 30 days

### Import Notes

- Running `bin/rails nps:import` multiple times is safe (upserts, no duplicates)
- Parks are identified by their `code` field
- Alerts are identified by their `nps_id` field
- Use `bin/rails nps:cleanup_old_alerts` to remove alerts older than 30 days

### Testing

```bash
bin/rails test          # Run test suite
bin/rubocop             # Check code style
bin/brakeman            # Security analysis
```
