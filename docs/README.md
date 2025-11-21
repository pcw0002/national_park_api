# API Documentation

This directory contains the OpenAPI specification for the National Parks API.

## What's Here

- **`openapi.yaml`** - Hand-crafted OpenAPI 3.1 specification
- Served via simple Rails controller at `/docs` and `/openapi.yaml`
- No gem dependencies (uses Swagger UI via CDN)

## Quick Start

**Easiest way to view the docs:**

1. Start the Rails server:
   ```bash
   bin/rails server
   ```

2. Visit **[http://localhost:3000/docs](http://localhost:3000/docs)**

This gives you an interactive Swagger UI where you can:
- Browse all endpoints
- View detailed request/response schemas
- Try out API calls directly from your browser
- Download the OpenAPI spec

## How It Works

The documentation is served by a simple setup:

1. **OpenAPI Spec**: `docs/openapi.yaml` - Hand-written specification (we should swap to Rspec and Rswag for larger codebases)
2. **Controller**: `app/controllers/docs_controller.rb` - Serves the UI and spec
3. **View**: `app/views/docs/index.html.erb` - Swagger UI HTML page (loads from CDN)
4. **Routes**:
   - `GET /docs` → Swagger UI interface
   - `GET /openapi.yaml` → Raw OpenAPI spec file

**No rswag gem or automatic generation** - this is a manually maintained spec that needs to be updated when the API changes.

## Alternative Viewing Options

### Import into Postman

1. Open Postman
2. Click **Import** → **File**
3. Select `docs/openapi.yaml`
4. All endpoints will be loaded as a collection

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/parks` | List all parks (paginated, supports `?state=CA` filter) |
| GET | `/api/v1/parks/:code` | Get a specific park by its unique code |
| GET | `/api/v1/parks/:park_code/alerts` | Get active alerts for a park (last 30 days) |
| GET | `/api/v1/stats` | Quick statistics |
| GET | `/api/v1/stats/detailed` | Comprehensive statistics with detailed breakdowns |

### Quick Examples

```bash
# List all parks (paginated)
curl http://localhost:3000/api/v1/parks

# Filter parks by state
curl http://localhost:3000/api/v1/parks?state=CA

# Get specific park (e.g., Yosemite)
curl http://localhost:3000/api/v1/parks/yose

# Get alerts for a park
curl http://localhost:3000/api/v1/parks/yose/alerts

# Get quick statistics
curl http://localhost:3000/api/v1/stats

# Get detailed statistics
curl http://localhost:3000/api/v1/stats/detailed
```

## Maintaining the Documentation

**Important:** The OpenAPI spec is hand-written and must be manually updated when the API changes.

### When to Update

Update `openapi.yaml` when you:
- Add/remove/modify endpoints
- Change request/response schemas
- Update error responses
- Add new query parameters or path variables
