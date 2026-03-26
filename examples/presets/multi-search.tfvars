# =============================================================================
# PRESET: Multi-Format Search
# =============================================================================
# Runs multiple searches simultaneously:
# - Historic Brawl
# - Commander
# =============================================================================

# -----------------------------------------------------------------------------
# HTTP Client Settings
# -----------------------------------------------------------------------------

# Optional: Use a custom User-Agent
# user_agent = "MyDeckAnalyzer/1.0 (your-email@example.com)"

# Optional: Add custom headers
# http_headers = {
#   "X-Custom-Auth" = "your-auth-token"
# }

# -----------------------------------------------------------------------------
# Global Settings
# -----------------------------------------------------------------------------

verbose_logging = true

# -----------------------------------------------------------------------------
# Historic Brawl Search Settings
# -----------------------------------------------------------------------------

# Settings are in searches.tf:
# - Format: historicBrawl
# - Sort: updated (descending)
# - Max decks: 100
# - Output: ./downloads/historic-brawl

# -----------------------------------------------------------------------------
# Commander Search Settings
# -----------------------------------------------------------------------------

# Settings are in searches.tf:
# - Format: commander
# - Sort: likes (descending)
# - Max decks: 100
# - Output: ./downloads/commander
