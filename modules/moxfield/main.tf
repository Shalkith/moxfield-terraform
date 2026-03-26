# =============================================================================
# MOXFIELD MODULE - MAIN
# =============================================================================

terraform {
  required_version = ">= 1.0"
  required_providers {
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
    local = {
      source  = "hashicorp/local"
      version = ">= 2.0"
    }
    external = {
      source  = "hashicorp/external"
      version = ">= 2.0"
    }
  }
}

locals {
  # Build query params based on search mode
  query_params = (
    var.search_mode == "custom" ? var.custom_search_parameters :
    var.search_mode == "popular" ? {
      pageNumber    = tostring(var.page_number)
      pageSize      = tostring(var.page_size)
      sortType      = "likes"
      sortDirection = "descending"
    } :
    var.search_mode == "recent" ? {
      pageNumber    = tostring(var.page_number)
      pageSize      = tostring(var.page_size)
      sortType      = "updated"
      sortDirection = "descending"
    } :
    merge(
      {
        pageNumber    = tostring(var.page_number)
        pageSize      = tostring(var.page_size)
        sortType      = var.sort_type
        sortDirection = var.sort_direction
      },
      var.format != "" ? { fmt = var.format } : {},
      var.hub_name != "" ? { hubName = var.hub_name } : {},
      var.deck_name != "" ? { deckName = var.deck_name } : {},
      var.author_user_names != "" ? { authorUserNames = var.author_user_names } : {},
      var.card_id != "" ? { cardId = var.card_id } : {},
      var.commander_card_id != "" ? { commanderCardId = var.commander_card_id } : {},
      var.partner_card_id != "" ? { partnerCardId = var.partner_card_id } : {},
      var.companion_card_id != "" ? { companionCardId = var.companion_card_id } : {},
      var.color_identity != "" ? { colorIdentity = var.color_identity } : {},
      var.exclude_color_identity != "" ? { excludeColorIdentity = var.exclude_color_identity } : {},
      var.min_bracket != null ? { minBracket = tostring(var.min_bracket) } : {},
      var.max_bracket != null ? { maxBracket = tostring(var.max_bracket) } : {}
    )
  )

  search_url = "${var.api_base_url}/decks/search?${join("&", [
    for key, value in local.query_params : "${key}=${urlencode(value)}"
  ])}"

  output_dir    = abspath(var.download_output_path)
  raw_dir       = "${local.output_dir}/raw"
  extracted_dir = "${local.output_dir}/extracted"
  decks_dir     = "${local.output_dir}/decks"

  script_path = "${path.module}/../../scripts/moxfield_api.py"
}

# Create output directories
resource "local_file" "output_dirs" {
  content  = ""
  filename = "${local.output_dir}/.keep"
  lifecycle { ignore_changes = [content] }
}

resource "local_file" "raw_dirs" {
  content  = ""
  filename = "${local.raw_dir}/.keep"
  lifecycle { ignore_changes = [content] }
}

resource "local_file" "extracted_dirs" {
  content  = ""
  filename = "${local.extracted_dir}/.keep"
  lifecycle { ignore_changes = [content] }
}

resource "local_file" "decks_dirs" {
  content  = ""
  filename = "${local.decks_dir}/.keep"
  lifecycle { ignore_changes = [content] }
}

# =============================================================================
# STEP 1: Search for decks
# =============================================================================
data "external" "moxfield_search" {
  depends_on = [local_file.output_dirs]
  program = [
    "python3", local.script_path, "search",
    "--url", local.search_url,
    "--output-dir", local.raw_dir,
    "--delay", tostring(var.request_delay_ms),
    "--max-retries", tostring(var.max_retries),
    "--user-agent", var.user_agent,
    length(var.http_headers) > 0 ? "--headers" : "", length(var.http_headers) > 0 ? jsonencode(var.http_headers) : "",
    var.verbose_logging ? "--verbose" : ""
  ]
  query = { search_url = local.search_url, api_key = var.moxfield_api_key }
}

locals {
  search_results       = jsondecode(data.external.moxfield_search.result.json)
  deck_ids_from_search = lookup(local.search_results, "deck_ids", [])
  all_deck_ids         = distinct(concat(var.deck_ids_to_fetch, local.deck_ids_from_search))
  # Apply limit if specified
  deck_count           = length(local.all_deck_ids)
  limited_count        = var.max_decks_to_download != null ? min(var.max_decks_to_download, local.deck_count) : local.deck_count
  limited_deck_ids     = slice(local.all_deck_ids, 0, local.limited_count)
}

# =============================================================================
# STEP 2: Fetch all decks using a single external data source
# This avoids the for_each dynamic key issue
# =============================================================================
data "external" "moxfield_fetch_all" {
  depends_on = [data.external.moxfield_search, local_file.decks_dirs]

  program = [
    "python3", local.script_path, "fetch-all",
    "--deck-ids", jsonencode(slice(local.all_deck_ids, 0, local.limited_count)),
    "--output-dir", local.decks_dir,
    "--include-cards", var.include_card_details ? "true" : "false",
    "--delay", tostring(var.request_delay_ms),
    "--max-retries", tostring(var.max_retries),
    "--user-agent", var.user_agent,
    length(var.http_headers) > 0 ? "--headers" : "", length(var.http_headers) > 0 ? jsonencode(var.http_headers) : "",
    var.verbose_logging ? "--verbose" : ""
  ]

  query = {
    deck_count = local.limited_count
    api_key    = var.moxfield_api_key
  }
}

# =============================================================================
# STEP 3: Extract data
# =============================================================================
data "external" "extract_data" {
  depends_on = [data.external.moxfield_fetch_all]

  program = [
    "python3", local.script_path, "extract",
    "--decks-dir", local.decks_dir,
    "--output-dir", local.extracted_dir,
    "--format", var.extract_format,
    var.verbose_logging ? "--verbose" : ""
  ]

  query = {
    deck_count = local.limited_count
  }
}

# =============================================================================
# STEP 4: Write metadata
# =============================================================================
locals {
  summary = {
    name                  = var.name
    search_parameters     = local.query_params
    total_decks_found     = local.deck_count
    decks_downloaded      = local.limited_count
    download_timestamp   = timestamp()
    output_directories = {
      raw       = local.raw_dir
      decks     = local.decks_dir
      extracted = local.extracted_dir
    }
    extract_format       = var.extract_format
    include_card_details = var.include_card_details
  }
}

resource "local_file" "metadata" {
  content  = jsonencode(local.summary)
  filename = "${local.output_dir}/metadata.json"
}
