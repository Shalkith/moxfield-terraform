# =============================================================================
# MOXFIELD TERRAFORM - ROOT MODULE
# =============================================================================
# Delegates to the moxfield submodule with configurable variables
# =============================================================================

module "moxfield" {
  source = "./modules/moxfield"

  # Search Configuration
  search_mode    = var.search_mode
  format         = var.format
  hub_name       = var.hub_name
  deck_name      = var.deck_name
  author_user_names = var.author_user_names
  card_id        = var.card_id
  commander_card_id = var.commander_card_id
  partner_card_id = var.partner_card_id
  companion_card_id = var.companion_card_id
  color_identity = var.color_identity
  exclude_color_identity = var.exclude_color_identity
  min_bracket    = var.min_bracket
  max_bracket    = var.max_bracket
  sort_type      = var.sort_type
  sort_direction = var.sort_direction
  page_number    = var.page_number
  page_size      = var.page_size

  # Custom Mode
  custom_search_parameters = var.custom_search_parameters

  # Direct Fetch
  deck_ids_to_fetch = var.deck_ids_to_fetch

  # Limits
  max_decks_to_download = var.max_decks_to_download

  # API Settings
  api_base_url    = var.api_base_url
  request_delay_ms = var.request_delay_ms
  max_retries     = var.max_retries

  # Output Settings
  download_output_path = var.download_output_path
  extract_format       = var.extract_format
  include_card_details = var.include_card_details
  save_raw_responses   = var.save_raw_responses

  # Auth
  moxfield_api_key = var.moxfield_api_key

  # HTTP Client
  user_agent   = var.user_agent
  http_headers = var.http_headers

  # Logging
  verbose_logging = var.verbose_logging

  # Notifications
  enable_notifications = var.enable_notifications
  webhook_url          = var.webhook_url
}

# =============================================================================
# OUTPUTS (Passthrough from module)
# =============================================================================

output "search_url" {
  description = "The constructed search API URL"
  value       = module.moxfield.search_url
}

output "total_decks_found" {
  description = "Total number of decks found from search"
  value       = module.moxfield.total_decks_found
}

output "decks_downloaded" {
  description = "Number of decks actually downloaded"
  value       = module.moxfield.decks_downloaded
}

output "deck_ids" {
  description = "List of downloaded deck IDs"
  value       = module.moxfield.deck_ids
}

output "output_directories" {
  description = "Paths to output directories"
  value       = module.moxfield.output_directories
}

output "extracted_files" {
  description = "Paths to extracted data files"
  value       = module.moxfield.extracted_files
}

output "metadata_file" {
  description = "Path to metadata summary file"
  value       = module.moxfield.metadata_file
}

output "download_summary" {
  description = "Summary of the download operation"
  value       = module.moxfield.download_summary
}
