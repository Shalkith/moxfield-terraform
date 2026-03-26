# =============================================================================
# EXAMPLE: Historic Brawl with Specific Filters
# =============================================================================
# This example mimics the filter structure from your API URL:
# ?fmt=historicBrawl&hubName=Affinity&...
# =============================================================================

module "moxfield" {
  source = "../.."

  # Search Configuration - specific filters
  search_mode    = "specific"
  format         = "historicBrawl"
  hub_name       = "Affinity"
  sort_type      = "updated"
  sort_direction = "descending"

  # Optional additional filters (uncomment as needed)
  # deck_name          = "test name"
  # author_user_names  = "shalkith"
  # card_id            = "VBxPK"
  # commander_card_id  = "AJXg0"
  # partner_card_id    = "x7ONn"
  # companion_card_id  = "AJXg0"
  # min_bracket        = 3
  # max_bracket        = 3

  # Pagination
  page_number = 1
  page_size   = 64

  # Download Settings
  extract_format       = "json"
  include_card_details = true

  # Output
  download_output_path = "./historic-brawl-output"
}

output "search_url_used" {
  value = module.moxfield.search_url
}

output "decks_downloaded" {
  value = module.moxfield.decks_downloaded
}
