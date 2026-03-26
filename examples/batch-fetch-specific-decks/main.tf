# =============================================================================
# EXAMPLE: Batch Fetch Specific Decks
# =============================================================================
# Instead of searching, provide a list of specific deck IDs to download
# Useful for:
# - Updating previously downloaded decks
# - Fetching curated lists
# - Synchronizing deck data
# =============================================================================

module "moxfield" {
  source = "../.."

  # Direct deck IDs (skip search)
  deck_ids_to_fetch = [
    # Replace with actual deck IDs from Moxfield URLs
    # Example: https://www.moxfield.com/decks/abc123
    # Deck ID is: abc123
    "deck-id-1",
    "deck-id-2",
    "deck-id-3",
  ]

  # Download settings
  extract_format       = "both"
  include_card_details = true
  save_raw_responses   = true

  # Output
  download_output_path = "./batch-fetch-output"

  # Rate limiting (important for batch operations)
  request_delay_ms = 500
  max_retries      = 3
}

output "fetched_decks" {
  value = {
    count     = module.moxfield.decks_downloaded
    deck_ids  = module.moxfield.deck_ids
  }
}

output "files_created" {
  value = module.moxfield.extracted_files
}
