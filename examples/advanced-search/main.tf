# =============================================================================
# EXAMPLE: Advanced Search with Multiple Conditions
# =============================================================================
# Demonstrates complex filtering:
# - Commander format
# - Specific commander
# - Power level 3-4
# - Created after a date
# - Contains specific card
# =============================================================================

module "moxfield" {
  source = "../.."

  # Complex filter configuration
  search_mode    = "specific"
  format         = "commander"

  # Find decks with specific commander
  commander_card_id = "AJXg0"  # Replace with actual card ID

  # Power level filter
  min_bracket = 3
  max_bracket = 4

  # Date filter (decks created after Jan 1, 2024)
  created_after = "2024-01-01T00:00:00Z"

  # Optional: Must contain specific card
  # card_id = "VBxPK"

  # Optional: Must have specific color identity
  # color_identity = "WUBRG"

  # Sort by most liked
  sort_type      = "likes"
  sort_direction = "descending"

  # Pagination
  page_number = 1
  page_size   = 64

  # Download settings
  max_decks_to_download = 50
  extract_format        = "both"
  include_card_details  = true

  # Output
  download_output_path = "./advanced-search-output"

  # Rate limiting
  request_delay_ms = 750
  max_retries      = 3
}

output "search_criteria" {
  value = {
    format         = "commander"
    commander_id   = "AJXg0"
    power_level    = "3-4"
    created_after  = "2024-01-01"
  }
}

output "results" {
  value = {
    decks_found     = module.moxfield.total_decks_found
    decks_downloaded = module.moxfield.decks_downloaded
  }
}

output "output_location" {
  value = module.moxfield.output_directories
}
