# =============================================================================
# PRESET: Historic Brawl with Affinity Theme
# =============================================================================
# Matches the filter structure from the example API URL
# =============================================================================

search_mode    = "specific"
format         = "historicBrawl"
hub_name       = "Affinity"
sort_type      = "updated"
sort_direction = "descending"

page_number = 1
page_size   = 64

extract_format        = "json"
include_card_details  = true
download_output_path = "./downloads/historic-brawl-affinity"
