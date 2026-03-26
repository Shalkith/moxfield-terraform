# =============================================================================
# PRESET: Competitive Commander (CEDH)
# =============================================================================
# Finds high-power commander decks (bracket 4-5)
# =============================================================================

search_mode    = "specific"
format         = "commander"
sort_type      = "likes"
sort_direction = "descending"

# Power level filters
min_bracket = 4
max_bracket = 5

# Optional: Filter by specific hubs
# hub_name = "CEDH"

page_number = 1
page_size   = 64

max_decks_to_download = 150

extract_format        = "both"
include_card_details  = true
download_output_path = "./downloads/competitive-commander"
