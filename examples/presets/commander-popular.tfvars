# =============================================================================
# PRESET: Commander Popular Decks
# =============================================================================
# Downloads the most liked Commander decks
# =============================================================================

search_mode = "popular"
format      = "commander"
sort_type   = "likes"
sort_direction = "descending"

page_number = 1
page_size   = 64

max_decks_to_download = 100

extract_format        = "both"
include_card_details  = true
save_raw_responses    = true

download_output_path = "./downloads/commander-popular"
