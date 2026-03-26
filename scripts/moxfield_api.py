#!/usr/bin/env python3
"""
Moxfield API Client for Terraform
=================================
Handles API requests, rate limiting, retries, and data extraction.

API Documentation: https://api2.moxfield.com/v2
Search Endpoint: /decks/search
Deck Endpoint: /decks/{deckId}

Author: Terraform Module
"""

import argparse
import json
import os
import sys
import time
import urllib.request
import urllib.parse
import urllib.error
from pathlib import Path
from typing import Dict, List, Optional, Any
from datetime import datetime


class MoxfieldAPI:
    """Moxfield API client with rate limiting and retry logic."""

    def __init__(
        self,
        api_key: Optional[str] = None,
        delay_ms: int = 500,
        max_retries: int = 3,
        verbose: bool = False,
        user_agent: Optional[str] = None,
        custom_headers: Optional[Dict[str, str]] = None
    ):
        self.api_key = api_key
        self.delay = delay_ms / 1000.0  # Convert to seconds
        self.max_retries = max_retries
        self.verbose = verbose
        self.last_request_time = 0

        # Default headers - Moxfield doesn't require auth for public endpoints
        self.headers = {
            "User-Agent": user_agent or "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
            "Accept": "application/json",
            "Accept-Language": "en-US,en;q=0.9",
        }

        # Add custom headers if provided
        if custom_headers:
            self.headers.update(custom_headers)

        if api_key:
            self.headers["Authorization"] = f"Bearer {api_key}"

    def _log(self, message: str):
        """Log message if verbose mode enabled."""
        if self.verbose:
            print(f"[MOXFIELD] {message}", file=sys.stderr)

    def _rate_limit(self):
        """Enforce rate limiting between requests."""
        elapsed = time.time() - self.last_request_time
        if elapsed < self.delay:
            sleep_time = self.delay - elapsed
            self._log(f"Rate limiting: sleeping {sleep_time:.2f}s")
            time.sleep(sleep_time)
        self.last_request_time = time.time()

    def _make_request(self, url: str, retries: int = 0) -> Dict[str, Any]:
        """Make HTTP request with retry logic."""
        self._rate_limit()

        try:
            self._log(f"Requesting: {url[:100]}...")
            req = urllib.request.Request(url, headers=self.headers)

            with urllib.request.urlopen(req, timeout=30) as response:
                data = response.read().decode("utf-8")
                return json.loads(data)

        except urllib.error.HTTPError as e:
            if e.code == 429 and retries < self.max_retries:  # Rate limited
                wait_time = 2 ** retries  # Exponential backoff
                self._log(f"Rate limited, waiting {wait_time}s...")
                time.sleep(wait_time)
                return self._make_request(url, retries + 1)
            raise

        except urllib.error.URLError as e:
            if retries < self.max_retries:
                wait_time = 2 ** retries
                self._log(f"Connection error, retrying in {wait_time}s: {e}")
                time.sleep(wait_time)
                return self._make_request(url, retries + 1)
            raise

    def search_decks(self, url: str) -> Dict[str, Any]:
        """
        Search decks using the Moxfield search API.

        Returns deck list with metadata and extracts deck IDs.
        """
        response = self._make_request(url)

        # Extract deck IDs from response
        deck_ids = []

        # Try different response structures
        if "data" in response and isinstance(response["data"], list):
            for deck in response["data"]:
                if "id" in deck:
                    deck_ids.append(deck["id"])
                elif "publicId" in deck:
                    deck_ids.append(deck["publicId"])
                elif "publicId" in deck:
                    deck_ids.append(deck["publicId"])

        elif "results" in response and isinstance(response["results"], list):
            for deck in response["results"]:
                if "id" in deck:
                    deck_ids.append(deck["id"])

        elif "decks" in response and isinstance(response["decks"], list):
            for deck in response["decks"]:
                if "id" in deck:
                    deck_ids.append(deck["id"])

        # Also save full pagination info
        pagination = {
            "total": response.get("total", len(deck_ids)),
            "page": response.get("page", 1),
            "page_size": response.get("pageSize", len(deck_ids)),
            "has_more": response.get("hasMore", False) or len(deck_ids) >= 64
        }

        return {
            "deck_ids": deck_ids,
            "pagination": pagination,
            "raw_response": response
        }

    def fetch_deck(self, deck_id: str, include_cards: bool = True) -> Dict[str, Any]:
        """
        Fetch full deck details by deck ID.

        API: GET /v2/decks/{deckId}
        """
        url = f"https://api2.moxfield.com/v2/decks/{deck_id}"

        # Add query params for card inclusion
        params = []
        if include_cards:
            params.append("includeCards=1")

        if params:
            url = f"{url}?{'&'.join(params)}"

        return self._make_request(url)


class DeckProcessor:
    """Process and extract deck data into various formats."""

    def __init__(self, verbose: bool = False):
        self.verbose = verbose

    def _log(self, message: str):
        if self.verbose:
            print(f"[PROCESSOR] {message}", file=sys.stderr)

    def extract_deck_summary(self, deck: Dict[str, Any]) -> Dict[str, Any]:
        """Extract key metadata from a deck."""
        summary = {
            "id": deck.get("id") or deck.get("publicId"),
            "name": deck.get("name", "Unknown"),
            "format": deck.get("format", "Unknown"),
            "author": deck.get("createdByUser", {}).get("userName", "Unknown"),
            "author_id": deck.get("createdByUser", {}).get("id"),
            "likes": deck.get("likeCount", 0),
            "views": deck.get("viewCount", 0),
            "created_at": deck.get("createdAt"),
            "updated_at": deck.get("updatedAt"),
            "is_public": deck.get("isPublic", True),
            "is_featured": deck.get("isFeatured", False),
        }

        # Extract colors
        if "colors" in deck:
            summary["colors"] = deck["colors"]
        elif "colorIdentity" in deck:
            summary["color_identity"] = deck["colorIdentity"]

        # Extract commander info
        if "commanders" in deck:
            summary["commanders"] = list(deck["commanders"].keys())

        if "companion" in deck and deck["companion"]:
            summary["companion"] = deck["companion"]

        # Extract bracket/power level
        if "bracket" in deck:
            summary["bracket"] = deck["bracket"]

        # Extract tags/hubs
        if "hubs" in deck:
            summary["hubs"] = [h.get("name") for h in deck["hubs"]]

        return summary

    def extract_card_list(self, deck: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Extract card list from deck data."""
        cards = []

        # Different deck formats store cards differently
        card_sources = [
            deck.get("mainboard", {}),
            deck.get("commanders", {}),
            deck.get("companions", {}),
            deck.get("sideboard", {}),
            deck.get("maybeboard", {}),
        ]

        for source in card_sources:
            if not isinstance(source, dict):
                continue

            for card_id, card_data in source.items():
                if not isinstance(card_data, dict):
                    continue

                card_info = {
                    "id": card_id,
                    "name": card_data.get("card", {}).get("name", "Unknown"),
                    "set": card_data.get("card", {}).get("set", ""),
                    "set_code": card_data.get("card", {}).get("set_code", ""),
                    "quantity": card_data.get("quantity", 1),
                    "category": self._categorize_card(source, deck),
                }

                # Add scryfall ID if available
                if "card" in card_data and "scryfall_id" in card_data["card"]:
                    card_info["scryfall_id"] = card_data["card"]["scryfall_id"]

                cards.append(card_info)

        return cards

    def _categorize_card(self, source: Dict, deck: Dict) -> str:
        """Determine card category (mainboard, commander, sideboard, etc.)."""
        if source == deck.get("commanders", {}):
            return "commander"
        elif source == deck.get("companions", {}):
            return "companion"
        elif source == deck.get("sideboard", {}):
            return "sideboard"
        elif source == deck.get("maybeboard", {}):
            return "maybeboard"
        return "mainboard"

    def convert_to_csv(self, decks: List[Dict[str, Any]]) -> str:
        """Convert deck summaries to CSV format."""
        import csv
        import io

        if not decks:
            return ""

        output = io.StringIO()
        fieldnames = list(decks[0].keys())
        writer = csv.DictWriter(output, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(decks)

        return output.getvalue()

    def convert_cards_to_csv(self, cards: List[Dict[str, Any]]) -> str:
        """Convert card list to CSV format."""
        import csv
        import io

        if not cards:
            return ""

        output = io.StringIO()
        fieldnames = list(cards[0].keys())
        writer = csv.DictWriter(output, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(cards)

        return output.getvalue()


def cmd_search(args):
    """Execute search command."""
    api = MoxfieldAPI(
        api_key=args.api_key or os.environ.get("MOXFIELD_API_KEY"),
        delay_ms=args.delay,
        max_retries=args.max_retries,
        verbose=args.verbose,
        user_agent=args.user_agent,
        custom_headers=json.loads(args.headers) if args.headers else None
    )

    result = api.search_decks(args.url)

    # Save raw response
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    raw_file = output_dir / f"search_{timestamp}.json"

    with open(raw_file, "w") as f:
        json.dump(result["raw_response"], f, indent=2)

    # Return result for Terraform
    output = {
        "json": json.dumps({
            "deck_ids": result["deck_ids"],
            "pagination": result["pagination"],
            "raw_file": str(raw_file)
        })
    }

    print(json.dumps(output))
    return 0


def cmd_fetch_deck(args):
    """Execute fetch deck command."""
    api = MoxfieldAPI(
        api_key=args.api_key or os.environ.get("MOXFIELD_API_KEY"),
        delay_ms=args.delay,
        max_retries=args.max_retries,
        verbose=args.verbose,
        user_agent=args.user_agent,
        custom_headers=json.loads(args.headers) if args.headers else None
    )

    deck = api.fetch_deck(
        args.deck_id,
        include_cards=args.include_cards.lower() == "true"
    )

    # Save deck
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    deck_file = output_dir / f"{args.deck_id}.json"
    with open(deck_file, "w") as f:
        json.dump(deck, f, indent=2)

    # Return result for Terraform
    output = {
        "json": json.dumps({
            "deck_id": args.deck_id,
            "file": str(deck_file),
            "name": deck.get("name", "Unknown")
        })
    }

    print(json.dumps(output))
    return 0


def cmd_fetch_all(args):
    """Fetch multiple decks in batch."""
    deck_ids = json.loads(args.deck_ids)

    api = MoxfieldAPI(
        api_key=args.api_key or os.environ.get("MOXFIELD_API_KEY"),
        delay_ms=args.delay,
        max_retries=args.max_retries,
        verbose=args.verbose,
        user_agent=args.user_agent,
        custom_headers=json.loads(args.headers) if args.headers else None
    )

    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    downloaded = []
    failed = []

    for deck_id in deck_ids:
        try:
            deck = api.fetch_deck(
                deck_id,
                include_cards=args.include_cards.lower() == "true"
            )

            deck_file = output_dir / f"{deck_id}.json"
            with open(deck_file, "w") as f:
                json.dump(deck, f, indent=2)

            downloaded.append(deck_id)

        except Exception as e:
            if args.verbose:
                print(f"Failed to fetch deck {deck_id}: {e}", file=sys.stderr)
            failed.append(deck_id)

    # Return result for Terraform
    output = {
        "json": json.dumps({
            "downloaded": downloaded,
            "failed": failed,
            "count": len(downloaded),
            "output_dir": str(output_dir)
        })
    }

    print(json.dumps(output))
    return 0


def cmd_extract(args):
    """Execute extract command."""
    processor = DeckProcessor(verbose=args.verbose)

    decks_dir = Path(args.decks_dir)
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    # Load all deck files
    deck_files = list(decks_dir.glob("*.json"))
    all_decks = []
    all_cards = []
    all_summaries = []

    for deck_file in deck_files:
        try:
            with open(deck_file) as f:
                deck = json.load(f)

            all_decks.append(deck)

            # Extract summary
            summary = processor.extract_deck_summary(deck)
            summary["source_file"] = str(deck_file)
            all_summaries.append(summary)

            # Extract cards
            cards = processor.extract_card_list(deck)
            for card in cards:
                card["deck_id"] = summary.get("id")
                card["deck_name"] = summary.get("name")
            all_cards.extend(cards)

        except Exception as e:
            print(f"Error processing {deck_file}: {e}", file=sys.stderr)
            continue

    # Generate outputs based on format
    files_created = {}

    if args.format in ["json", "both"]:
        # Decks JSON
        decks_json = output_dir / "decks.json"
        with open(decks_json, "w") as f:
            json.dump(all_decks, f, indent=2)
        files_created["decks_json"] = str(decks_json)

        # Summaries JSON
        summaries_json = output_dir / "summaries.json"
        with open(summaries_json, "w") as f:
            json.dump(all_summaries, f, indent=2)
        files_created["summaries_json"] = str(summaries_json)

        # Cards JSON
        cards_json = output_dir / "cards.json"
        with open(cards_json, "w") as f:
            json.dump(all_cards, f, indent=2)
        files_created["cards_json"] = str(cards_json)

    if args.format in ["csv", "both"]:
        # Summaries CSV
        if all_summaries:
            summaries_csv = output_dir / "summaries.csv"
            with open(summaries_csv, "w", newline="") as f:
                f.write(processor.convert_to_csv(all_summaries))
            files_created["summaries_csv"] = str(summaries_csv)

        # Cards CSV
        if all_cards:
            cards_csv = output_dir / "cards.csv"
            with open(cards_csv, "w", newline="") as f:
                f.write(processor.convert_cards_to_csv(all_cards))
            files_created["cards_csv"] = str(cards_csv)

    # Return result for Terraform
    output = {
        "json": json.dumps({
            "files": files_created,
            "deck_count": len(all_decks),
            "card_count": len(all_cards),
            "summary_count": len(all_summaries)
        })
    }

    print(json.dumps(output))
    return 0


def main():
    parser = argparse.ArgumentParser(
        description="Moxfield API Client for Terraform"
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    # Global options
    parser.add_argument("--verbose", "-v", action="store_true",
                        help="Enable verbose output")
    parser.add_argument("--api-key",
                        help="Moxfield API key")
    parser.add_argument("--user-agent",
                        default="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
                        help="Custom User-Agent string")
    parser.add_argument("--headers",
                        help="Additional HTTP headers as JSON string")

    # Search command
    search_parser = subparsers.add_parser("search", help="Search decks")
    search_parser.add_argument("--url", required=True,
                               help="Search API URL")
    search_parser.add_argument("--output-dir", required=True,
                               help="Output directory for raw responses")
    search_parser.add_argument("--delay", type=int, default=500,
                               help="Request delay in milliseconds")
    search_parser.add_argument("--max-retries", type=int, default=3,
                               help="Maximum retry attempts")
    search_parser.set_defaults(func=cmd_search)

    # Fetch deck command
    fetch_parser = subparsers.add_parser("fetch-deck", help="Fetch single deck")
    fetch_parser.add_argument("--deck-id", required=True,
                              help="Deck ID to fetch")
    fetch_parser.add_argument("--output-dir", required=True,
                              help="Output directory for deck file")
    fetch_parser.add_argument("--include-cards", default="true",
                              help="Include card details (true/false)")
    fetch_parser.add_argument("--delay", type=int, default=500,
                              help="Request delay in milliseconds")
    fetch_parser.add_argument("--max-retries", type=int, default=3,
                              help="Maximum retry attempts")
    fetch_parser.set_defaults(func=cmd_fetch_deck)

    # Fetch-all command
    fetch_all_parser = subparsers.add_parser("fetch-all", help="Fetch multiple decks at once")
    fetch_all_parser.add_argument("--deck-ids", required=True,
                                  help="JSON array of deck IDs to fetch")
    fetch_all_parser.add_argument("--output-dir", required=True,
                                  help="Output directory for deck files")
    fetch_all_parser.add_argument("--include-cards", default="true",
                                  help="Include card details (true/false)")
    fetch_all_parser.add_argument("--delay", type=int, default=500,
                                  help="Request delay in milliseconds")
    fetch_all_parser.add_argument("--max-retries", type=int, default=3,
                                  help="Maximum retry attempts")
    fetch_all_parser.add_argument("--user-agent",
                                  default="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
                                  help="Custom User-Agent string")
    fetch_all_parser.add_argument("--headers",
                                  help="Additional HTTP headers as JSON string")
    fetch_all_parser.set_defaults(func=cmd_fetch_all)

    # Extract command
    extract_parser = subparsers.add_parser("extract", help="Extract data from downloaded decks")
    extract_parser.add_argument("--decks-dir", required=True,
                                help="Directory containing deck JSON files")
    extract_parser.add_argument("--output-dir", required=True,
                                help="Output directory for extracted data")
    extract_parser.add_argument("--format", choices=["json", "csv", "both"],
                                default="json", help="Output format")
    extract_parser.set_defaults(func=cmd_extract)

    args = parser.parse_args()

    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
