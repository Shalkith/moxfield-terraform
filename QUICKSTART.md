# Moxfield Terraform - Quick Start Guide

## Installation

### Prerequisites
- Terraform >= 1.0
- Python >= 3.7

### Step 1: Copy Configuration

```bash
cd moxfield-terraform
cp terraform.tfvars.example terraform.tfvars
```

### Step 2: Configure Your Search

Edit `terraform.tfvars` with your filters:

```hcl
# Example: Download popular Commander decks
search_mode    = "popular"
format         = "commander"
sort_type      = "likes"

max_decks_to_download = 100
extract_format        = "both"
```

### Step 3: Initialize and Apply

```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Download decks
terraform apply
```

## Quick Presets

Use preset configurations for common searches:

```bash
# Commander popular decks
cp examples/presets/commander-popular.tfvars terraform.tfvars

# Historic Brawl with Affinity
cp examples/presets/historic-brawl-affinity.tfvars terraform.tfvars

# Competitive Commander (bracket 4-5)
cp examples/presets/competitive-commander.tfvars terraform.tfvars

# Recently updated decks
cp examples/presets/recent-updates.tfvars terraform.tfvars
```

Then apply:

```bash
terraform apply
```

## Using Make (Optional)

```bash
# Show all commands
make help

# Initialize
make init

# Plan and apply
make plan
make apply

# Clean up
make clean

# Use presets
make apply-cmdr
make apply-hb
make apply-recent
```

## Output Structure

After running, you'll find:

```
downloads/
├── raw/              # API responses
├── decks/            # Individual deck JSONs
├── extracted/        # Processed data
│   ├── summaries.json    # Deck metadata
│   ├── summaries.csv
│   ├── cards.json        # All cards
│   ├── cards.csv
│   └── decks.json
└── metadata.json     # Download summary
```

## Common Filters

| Filter | Example | Description |
|--------|---------|-------------|
| `format` | `"commander"` | Game format |
| `hub_name` | `"Affinity"` | Theme/hub |
| `card_id` | `"VBxPK"` | Contains card |
| `commander_card_id` | `"AJXg0"` | Specific commander |
| `min_bracket` | `4` | Min power level |
| `max_bracket` | `5` | Max power level |
| `sort_type` | `"likes"` | Sort by likes |

## Search Modes

- **`specific`**: Use individual filter variables
- **`popular`**: Most liked decks
- **`recent`**: Recently updated
- **`custom`**: Define your own URL parameters

## Troubleshooting

### Rate Limiting

Add delay between requests:

```hcl
request_delay_ms = 1000  # 1 second
```

### Large Downloads

Limit results:

```hcl
max_decks_to_download = 50
```

### Python Not Found

Ensure Python is in PATH or use full path:

```bash
terraform apply -var="python_path=/usr/bin/python3"
```

## Next Steps

- See `README.md` for full documentation
- Check `examples/` for advanced use cases
- Edit `terraform.tfvars` to customize filters
