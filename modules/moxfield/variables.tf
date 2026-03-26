# =============================================================================
# MOXFIELD MODULE - VARIABLES
# =============================================================================

variable "name" {
  description = "Name identifier for this search (used in outputs)"
  type        = string
  default     = "moxfield"
}

variable "search_mode" {
  description = "Search mode: specific, popular, recent, or custom"
  type        = string
  default     = "specific"
}

variable "format" {
  description = "Deck format"
  type        = string
  default     = ""
}

variable "hub_name" {
  description = "Hub/theme name"
  type        = string
  default     = ""
}

variable "deck_name" {
  description = "Partial deck name"
  type        = string
  default     = ""
}

variable "author_user_names" {
  description = "Author usernames"
  type        = string
  default     = ""
}

variable "card_id" {
  description = "Card ID to include"
  type        = string
  default     = ""
}

variable "commander_card_id" {
  description = "Commander card ID"
  type        = string
  default     = ""
}

variable "partner_card_id" {
  description = "Partner card ID"
  type        = string
  default     = ""
}

variable "companion_card_id" {
  description = "Companion card ID"
  type        = string
  default     = ""
}

variable "color_identity" {
  description = "Color identity"
  type        = string
  default     = ""
}

variable "exclude_color_identity" {
  description = "Color identity to exclude"
  type        = string
  default     = ""
}

variable "min_bracket" {
  description = "Minimum bracket"
  type        = number
  default     = null
}

variable "max_bracket" {
  description = "Maximum bracket"
  type        = number
  default     = null
}

variable "sort_type" {
  description = "Sort field"
  type        = string
  default     = "updated"
}

variable "sort_direction" {
  description = "Sort direction"
  type        = string
  default     = "descending"
}

variable "page_number" {
  description = "Page number"
  type        = number
  default     = 1
}

variable "page_size" {
  description = "Page size"
  type        = number
  default     = 64
}

variable "custom_search_parameters" {
  description = "Custom search parameters"
  type        = map(string)
  default     = {}
}

variable "deck_ids_to_fetch" {
  description = "Specific deck IDs"
  type        = list(string)
  default     = []
}

variable "max_decks_to_download" {
  description = "Max decks to download"
  type        = number
  default     = null
}

variable "api_base_url" {
  description = "API base URL"
  type        = string
  default     = "https://api2.moxfield.com/v2"
}

variable "request_delay_ms" {
  description = "Request delay in ms"
  type        = number
  default     = 500
}

variable "max_retries" {
  description = "Max retries"
  type        = number
  default     = 3
}

variable "download_output_path" {
  description = "Output path"
  type        = string
  default     = "./downloads"
}

variable "extract_format" {
  description = "Extract format"
  type        = string
  default     = "json"
}

variable "include_card_details" {
  description = "Include card details"
  type        = bool
  default     = true
}

variable "save_raw_responses" {
  description = "Save raw responses"
  type        = bool
  default     = true
}

variable "moxfield_api_key" {
  description = "API key"
  type        = string
  sensitive   = true
  default     = ""
}

variable "verbose_logging" {
  description = "Verbose logging"
  type        = bool
  default     = false
}

variable "enable_notifications" {
  description = "Enable notifications"
  type        = bool
  default     = false
}

variable "webhook_url" {
  description = "Webhook URL"
  type        = string
  default     = ""
}

variable "user_agent" {
  description = "Custom User-Agent string for HTTP requests"
  type        = string
  default     = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
}

variable "http_headers" {
  description = "Additional HTTP headers as a map"
  type        = map(string)
  default     = {}
}
