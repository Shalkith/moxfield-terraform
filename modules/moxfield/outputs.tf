# =============================================================================
# MOXFIELD MODULE - OUTPUTS
# =============================================================================

output "search_url" {
  description = "The constructed search API URL"
  value       = local.search_url
}

output "total_decks_found" {
  description = "Total number of decks found"
  value       = length(local.all_deck_ids)
}

output "decks_downloaded" {
  description = "Number of decks downloaded"
  value       = length(local.limited_deck_ids)
}

output "deck_ids" {
  description = "List of downloaded deck IDs"
  value       = local.limited_deck_ids
}

output "output_directories" {
  description = "Output directory paths"
  value       = local.summary.output_directories
}

output "extracted_files" {
  description = "Paths to extracted files"
  value       = lookup(jsondecode(data.external.extract_data.result.json), "files", {})
}

output "metadata_file" {
  description = "Path to metadata file"
  value       = "${local.output_dir}/metadata.json"
}

output "download_summary" {
  description = "Download operation summary"
  value       = local.summary
}

output "name" {
  description = "Search name identifier"
  value       = var.name
}
