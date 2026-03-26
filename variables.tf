# =============================================================================
# MOXFIELD TERRAFORM - VARIABLES
# =============================================================================
# All filter parameters from: https://api2.moxfield.com/v2/decks/search
# =============================================================================

# -----------------------------------------------------------------------------
# Pagination & Sorting
# -----------------------------------------------------------------------------

variable "page_number" {
  description = "Page number for pagination (1-based)"
  type        = number
  default     = 1
}

variable "page_size" {
  description = "Number of decks per page (max 64)"
  type        = number
  default     = 64
  validation {
    condition     = var.page_size >= 1 && var.page_size <= 64
    error_message = "Page size must be between 1 and 64."
  }
}

variable "sort_type" {
  description = "Field to sort by: updated, created, name, likes, views"
  type        = string
  default     = "updated"
  validation {
    condition     = contains(["updated", "created", "name", "likes", "views"], var.sort_type)
    error_message = "Sort type must be one of: updated, created, name, likes, views."
  }
}

variable "sort_direction" {
  description = "Sort direction: ascending or descending"
  type        = string
  default     = "descending"
  validation {
    condition     = contains(["ascending", "descending"], var.sort_direction)
    error_message = "Sort direction must be ascending or descending."
  }
}

# -----------------------------------------------------------------------------
# Format & Game Type Filters
# -----------------------------------------------------------------------------

variable "format" {
  description = "Deck format: standard, pioneer, modern, legacy, vintage, commander, pauper, historic, historicBrawl, brawl, explorer, alchemy, timeless, etc."
  type        = string
  default     = ""
}

variable "hub_name" {
  description = "Hub/Theme name filter (e.g., Affinity, Artifacts, etc.)"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# Deck Metadata Filters
# -----------------------------------------------------------------------------

variable "deck_name" {
  description = "Partial deck name to search for"
  type        = string
  default     = ""
}

variable "author_user_names" {
  description = "Comma-separated list of author usernames to filter by"
  type        = string
  default     = ""
}

variable "author_user_ids" {
  description = "Comma-separated list of author user IDs to filter by"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# Card Inclusion Filters
# -----------------------------------------------------------------------------

variable "card_id" {
  description = "Card ID that must be included in the deck"
  type        = string
  default     = ""
}

variable "card_ids" {
  description = "List of card IDs that must be included (all required)"
  type        = list(string)
  default     = []
}

variable "exclude_card_id" {
  description = "Card ID that must NOT be in the deck"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# Commander/Brawl Specific Filters
# -----------------------------------------------------------------------------

variable "commander_card_id" {
  description = "Commander card ID filter (for Commander/Brawl formats)"
  type        = string
  default     = ""
}

variable "commander_card_ids" {
  description = "List of commander card IDs (OR match)"
  type        = list(string)
  default     = []
}

variable "partner_card_id" {
  description = "Partner commander card ID"
  type        = string
  default     = ""
}

variable "companion_card_id" {
  description = "Companion card ID filter"
  type        = string
  default     = ""
}

variable "color_identity" {
  description = "Color identity filter (e.g., WUBRG, WR, etc.)"
  type        = string
  default     = ""
}

variable "exclude_color_identity" {
  description = "Color identity to exclude"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# Bracket/Quality Filters
# -----------------------------------------------------------------------------

variable "min_bracket" {
  description = "Minimum bracket rating (1-5 for Commander power level)"
  type        = number
  default     = null
  validation {
    condition     = var.min_bracket == null || (var.min_bracket >= 1 && var.min_bracket <= 5)
    error_message = "Min bracket must be between 1 and 5."
  }
}

variable "max_bracket" {
  description = "Maximum bracket rating (1-5 for Commander power level)"
  type        = number
  default     = null
  validation {
    condition     = var.max_bracket == null || (var.max_bracket >= 1 && var.max_bracket <= 5)
    error_message = "Max bracket must be between 1 and 5."
  }
}

# -----------------------------------------------------------------------------
# Date Range Filters
# -----------------------------------------------------------------------------

variable "created_after" {
  description = "Filter decks created after this date (ISO 8601 format)"
  type        = string
  default     = ""
}

variable "created_before" {
  description = "Filter decks created before this date (ISO 8601 format)"
  type        = string
  default     = ""
}

variable "updated_after" {
  description = "Filter decks updated after this date (ISO 8601 format)"
  type        = string
  default     = ""
}

# -----------------------------------------------------------------------------
# Deck Status Filters
# -----------------------------------------------------------------------------

variable "is_public" {
  description = "Filter by public visibility status"
  type        = bool
  default     = null
}

variable "is_featured" {
  description = "Filter for featured decks only"
  type        = bool
  default     = false
}

variable "is_collaborative" {
  description = "Filter for collaborative decks"
  type        = bool
  default     = null
}

# -----------------------------------------------------------------------------
# Performance & API Settings
# -----------------------------------------------------------------------------

variable "api_base_url" {
  description = "Moxfield API base URL"
  type        = string
  default     = "https://api2.moxfield.com/v2"
}

variable "request_delay_ms" {
  description = "Delay between API requests in milliseconds (rate limiting)"
  type        = number
  default     = 500
}

variable "max_retries" {
  description = "Maximum number of retries for failed requests"
  type        = number
  default     = 3
}

variable "download_output_path" {
  description = "Directory path for downloaded deck files"
  type        = string
  default     = "./downloads"
}

variable "extract_format" {
  description = "Output format for extracted data: json, csv, or both"
  type        = string
  default     = "json"
  validation {
    condition     = contains(["json", "csv", "both"], var.extract_format)
    error_message = "Extract format must be json, csv, or both."
  }
}

variable "include_card_details" {
  description = "Whether to fetch full card details for each deck"
  type        = bool
  default     = true
}

variable "save_raw_responses" {
  description = "Whether to save raw API responses"
  type        = bool
  default     = true
}

variable "moxfield_api_key" {
  description = "Moxfield API key (if required for authentication)"
  type        = string
  sensitive   = true
  default     = ""
}

# -----------------------------------------------------------------------------
# Search Mode Configuration
# -----------------------------------------------------------------------------

variable "search_mode" {
  description = "Search mode: specific (use filters), popular (top liked), recent (latest updated), or custom (define your own parameters)"
  type        = string
  default     = "specific"
  validation {
    condition     = contains(["specific", "popular", "recent", "custom"], var.search_mode)
    error_message = "Search mode must be specific, popular, recent, or custom."
  }
}

variable "custom_search_parameters" {
  description = "Custom URL query parameters for search_mode=custom"
  type        = map(string)
  default     = {}
}

variable "max_decks_to_download" {
  description = "Maximum number of decks to download (null for unlimited)"
  type        = number
  default     = null
}

variable "deck_ids_to_fetch" {
  description = "Specific deck IDs to fetch (bypasses search)"
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------------------------
# Notification & Logging
# -----------------------------------------------------------------------------

variable "enable_notifications" {
  description = "Enable notification webhooks on completion"
  type        = bool
  default     = false
}

variable "webhook_url" {
  description = "Webhook URL for notifications"
  type        = string
  default     = ""
}

variable "verbose_logging" {
  description = "Enable verbose logging"
  type        = bool
  default     = false
}

# -----------------------------------------------------------------------------
# HTTP Client Configuration
# -----------------------------------------------------------------------------

variable "user_agent" {
  description = "Custom User-Agent string for HTTP requests to Moxfield API"
  type        = string
  default     = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
}

variable "http_headers" {
  description = "Additional HTTP headers to send with API requests"
  type        = map(string)
  default     = {}
}
