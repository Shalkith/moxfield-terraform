# Moxfield Terraform Module

A flexible, configurable Terraform module for downloading and extracting Magic: The Gathering deck data from [Moxfield](https://www.moxfield.com).

## Features

- **Flexible Search**: Support for all Moxfield API filters (format, commander, cards, author, etc.)
- **Multiple Search Modes**:
  - `specific`: Build queries from individual filter variables
  - `popular`: Get most liked decks
  - `recent`: Get recently updated decks
  - `custom`: Define your own query parameters
- **Rate Limiting**: Built-in delays and retry logic to respect API limits
- **Data Extraction**: Convert deck data to JSON and/or CSV formats
- **Card Details**: Optionally fetch full card information for each deck
- **Incremental Updates**: Fetch specific deck IDs or search for new decks
- **Multiple Searches**: Run multiple searches in parallel for different formats
- **Custom User-Agent**: Configurable User-Agent and HTTP headers

## Quick Start

```bash
# Clone/copy the module
cd moxfield-terraform

# Copy example configuration
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your filters
# nano terraform.tfvars

# Initialize Terraform
terraform init

# Plan the execution
terraform plan

# Apply (download decks)
terraform apply
```

## Configuration

### Search Parameters

All parameters from the Moxfield search API are supported:

| Parameter | Description | Example |
|-----------|-------------|---------|
| `format` | Deck format | `"commander"`, `"pioneer"`, `"modern"`, `"historicBrawl"` |
| `hub_name` | Theme/hub name | `"Affinity"`, `"Artifacts"` |
| `deck_name` | Partial deck name search | `"Goblin"` |
| `author_user_names` | Filter by author | `"shalkith"` |
| `card_id` | Decks containing specific card | `"VBxPK"` |
| `commander_card_id` | Decks with specific commander | `"AJXg0"` |
| `color_identity` | Color identity filter | `"WUBRG"`, `"WR"` |
| `min_bracket` / `max_bracket` | Power level (1-5) | `3` |
| `sort_type` | Sort field | `"updated"`, `"created"`, `"name"`, `"likes"`, `"views"` |
| `sort_direction` | Sort direction | `"ascending"`, `"descending"` |

### Search Modes

#### Mode: `specific` (default)
Build queries from individual filter variables:

```hcl
search_mode         = "specific"
format              = "commander"
min_bracket         = 3
max_bracket         = 3
sort_type           = "likes"
sort_direction      = "descending"
```

#### Mode: `popular`
Get most liked decks:

```hcl
search_mode = "popular"
format      = "commander"
page_size   = 64
```

#### Mode: `recent`
Get recently updated decks:

```hcl
search_mode = "recent"
format      = "pioneer"
page_size   = 64
```

#### Mode: `custom`
Define custom query parameters:

```hcl
search_mode = "custom"
custom_search_parameters = {
  "fmt"        = "commander"
  "minBracket" = "4"
  "isFeatured" = "true"
}
```

### Multiple Searches (searches.tf)

Run multiple searches simultaneously by editing `searches.tf`:

```hcl
module "historic_brawl_search" {
  source = "./modules/moxfield"

  name           = "historic-brawl"
  format         = "historicBrawl"
  sort_type      = "updated"
  sort_direction = "descending"
  max_decks_to_download = 100
  download_output_path = "./downloads/historic-brawl"
}

module "commander_search" {
  source = "./modules/moxfield"

  name           = "commander"
  format         = "commander"
  sort_type      = "likes"
  sort_direction = "descending"
  max_decks_to_download = 100
  download_output_path = "./downloads/commander"
}
```

### HTTP Client Configuration

Configure custom User-Agent and headers:

```hcl
# Custom User-Agent
user_agent = "MyDeckAnalyzer/1.0 (contact@example.com)"

# Additional HTTP headers
http_headers = {
  "X-Custom-Auth" = "your-auth-token"
  "Accept-Language" = "en-US"
}
```

### Fetch Specific Decks

Bypass search and fetch specific deck IDs:

```hcl
deck_ids_to_fetch = [
  "abc123",
  "def456"
]
```

## Output Structure

```
downloads/
├── raw/              # Raw API responses
│   └── search_*.json
├── decks/            # Individual deck JSON files
│   ├── {deck_id}.json
│   └── ...
├── extracted/        # Processed data
│   ├── summaries.json    # Deck metadata
│   ├── summaries.csv
│   ├── cards.json        # All cards from all decks
│   ├── cards.csv
│   └── decks.json        # Full deck data
└── metadata.json     # Download summary
```

## Example Use Cases

### Download All Commander Decks Updated This Week

```hcl
format         = "commander"
updated_after  = "2024-01-15T00:00:00Z"
sort_type      = "updated"
sort_direction = "descending"
```

### Find Competitive Decks with Specific Commander

```hcl
format              = "commander"
commander_card_id   = "AJXg0"
min_bracket         = 4
max_bracket         = 5
sort_type           = "likes"
```

### Extract Data for Analysis

```hcl
search_mode          = "popular"
format               = "commander"
max_decks_to_download = 500
extract_format        = "both"  # JSON and CSV
include_card_details  = true
```

## Requirements

- Terraform >= 1.0
- Python >= 3.7

## API Reference

The module uses the Moxfield API:
- Search: `GET /v2/decks/search`
- Deck: `GET /v2/decks/{deckId}`

Base URL: `https://api2.moxfield.com/v2`

## Outputs

| Output | Description |
|--------|-------------|
| `search_url` | The constructed API search URL |
| `total_decks_found` | Number of decks found from search |
| `decks_downloaded` | Number of decks actually downloaded |
| `deck_ids` | List of downloaded deck IDs |
| `output_directories` | Paths to output directories |
| `extracted_files` | Paths to extracted data files |
| `metadata_file` | Path to metadata summary |

## Troubleshooting

### Rate Limiting

If you hit rate limits, increase `request_delay_ms`:

```hcl
request_delay_ms = 1000  # 1 second between requests
```

### Large Downloads

For large dataset downloads, use pagination:

```hcl
page_number = 1
page_size   = 64  # Max
```

## License

MIT
