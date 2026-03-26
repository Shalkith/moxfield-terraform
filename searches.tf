# =============================================================================
# MOXFIELD TERRAFORM - MULTIPLE SEARCH CONFIGURATIONS
# =============================================================================
# This file contains multiple pre-configured searches for different formats.
# Each search creates its own output directory with isolated data.
# =============================================================================

# =============================================================================
# SEARCH 1: Historic Brawl Decks
# =============================================================================
module "historic_brawl_search" {
  source = "./modules/moxfield"

  name = "historic-brawl"

  # Format Configuration
  search_mode    = "specific"
  format         = "historicBrawl"
  sort_type      = "updated"
  sort_direction = "descending"

  # Pagination
  page_number = 1
  page_size   = 64

  # Download Settings
  max_decks_to_download = 100
  extract_format        = "both"  # json + csv
  include_card_details  = true
  save_raw_responses    = true

  # Output
  download_output_path = "./downloads/historic-brawl"

  # HTTP Client Settings
  user_agent   = var.user_agent
  http_headers = var.http_headers

  # Rate Limiting
  request_delay_ms = 750
  max_retries      = 3

  # Logging
  verbose_logging = var.verbose_logging
}

# =============================================================================
# SEARCH 2: Commander Decks
# =============================================================================
module "commander_search" {
  source = "./modules/moxfield"

  name = "commander"

  # Format Configuration
  search_mode    = "specific"
  format         = "commander"
  sort_type      = "likes"  # Sort by popularity
  sort_direction = "descending"

  # Pagination
  page_number = 1
  page_size   = 64

  # Optional: Filter by power bracket
  # min_bracket = 3
  # max_bracket = 5

  # Download Settings
  max_decks_to_download = 100
  extract_format        = "both"
  include_card_details  = true
  save_raw_responses    = true

  # Output
  download_output_path = "./downloads/commander"

  # HTTP Client Settings
  user_agent   = var.user_agent
  http_headers = var.http_headers

  # Rate Limiting
  request_delay_ms = 750
  max_retries      = 3

  # Logging
  verbose_logging = var.verbose_logging
}

# =============================================================================
# SEARCH 3: Commander Competitive (Bracket 4-5)
# =============================================================================
# Uncomment to enable this search
# module "commander_competitive_search" {
#   source = "./modules/moxfield"
#
#   name = "commander-competitive"
#
#   search_mode    = "specific"
#   format         = "commander"
#   sort_type      = "likes"
#   sort_direction = "descending"
#
#   # Power level filter for competitive decks
#   min_bracket = 4
#   max_bracket = 5
#
#   page_number = 1
#   page_size   = 64
#
#   max_decks_to_download = 50
#   extract_format        = "both"
#   include_card_details  = true
#
#   download_output_path = "./downloads/commander-competitive"
#
#   user_agent   = var.user_agent
#   http_headers = var.http_headers
#   request_delay_ms = 750
# }

# =============================================================================
# SEARCH 4: Historic Brawl with Theme
# =============================================================================
# Uncomment to enable this search
# module "historic_brawl_themed_search" {
#   source = "./modules/moxfield"
#
#   name = "historic-brawl-themed"
#
#   search_mode    = "specific"
#   format         = "historicBrawl"
#   hub_name       = "Artifacts"  # Change to desired theme
#   sort_type      = "likes"
#   sort_direction = "descending"
#
#   page_number = 1
#   page_size   = 64
#
#   max_decks_to_download = 50
#   extract_format        = "both"
#   include_card_details  = true
#
#   download_output_path = "./downloads/historic-brawl-themed"
#
#   user_agent   = var.user_agent
#   http_headers = var.http_headers
#   request_delay_ms = 750
# }

# =============================================================================
# AGGREGATE OUTPUTS
# =============================================================================

output "historic_brawl_results" {
  description = "Historic Brawl search results"
  value = {
    format          = "historicBrawl"
    decks_found     = module.historic_brawl_search.total_decks_found
    decks_downloaded = module.historic_brawl_search.decks_downloaded
    output_dir      = module.historic_brawl_search.output_directories
    metadata_file   = module.historic_brawl_search.metadata_file
  }
}

output "commander_results" {
  description = "Commander search results"
  value = {
    format          = "commander"
    decks_found     = module.commander_search.total_decks_found
    decks_downloaded = module.commander_search.decks_downloaded
    output_dir      = module.commander_search.output_directories
    metadata_file   = module.commander_search.metadata_file
  }
}

output "all_search_results" {
  description = "Summary of all searches"
  value = {
    historic_brawl = {
      decks_downloaded = module.historic_brawl_search.decks_downloaded
      output_path     = "./downloads/historic-brawl"
    }
    commander = {
      decks_downloaded = module.commander_search.decks_downloaded
      output_path     = "./downloads/commander"
    }
  }
}
