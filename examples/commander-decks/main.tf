# =============================================================================
# EXAMPLE: Download Commander Decks
# =============================================================================
# This example downloads popular Commander decks for analysis
# =============================================================================

module "moxfield" {
  source = "../.."

  # Search Configuration
  search_mode    = "popular"
  format         = "commander"
  sort_type      = "likes"
  sort_direction = "descending"

  # Pagination
  page_number = 1
  page_size   = 64

  # Download Settings
  max_decks_to_download = 100
  extract_format        = "both"
  include_card_details  = true

  # Output
  download_output_path = "./commander-decks-output"
}

output "decks_downloaded" {
  value = module.moxfield.decks_downloaded
}

output "output_directories" {
  value = module.moxfield.output_directories
}
