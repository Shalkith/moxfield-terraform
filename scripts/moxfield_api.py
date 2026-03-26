#!/usr/bin/env python3
"""
Moxfield API Client for Terraform
=================================
Handles API requests, rate limiting, retries, and data extraction.

API Documentation: https://api2.moxfield.com/v2
Search Endpoint: /decks/search
Deck Endpoint: /v2/decks/{deckId}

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
        self.delay = delay_ms / 1000.0
        self.max_retries = max_retries
        self.verbose = verbose
        self.last_request_time = 0

        self.headers = {
            "User-Agent": user_agent or "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
            "Accept": "application/json",
            "Accept-Language": "en-US,en;q=0.9",
        }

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
            if e.code == 429 and retries < self.max_retries:
                wait_time = 2 ** retries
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
        """Search decks using the Moxfield search API."""
        response = self._make_request(url)

        deck_ids = []

        if "data" in response and isinstance(response["data"], list):
            for deck in response["data"]:
                if "id" in deck:
                    deck_ids.append(deck["id"])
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
        """Fetch full deck details by deck ID."""
        url = f"https://api2.moxfield.com/v2/decks/{deck_id}"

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

        if "colors" in deck:
            summary["colors"] = deck["colors"]
        elif "colorIdentity" in deck:
            summary["color_identity"] = deck["colorIdentity"]

        if "commanders" in deck:
            summary["commanders"] = list(deck["commanders"].keys())

        if "companion" in deck and deck["companion"]:
            summary["companion"] = deck["companion"]

        if "bracket" in deck:
            summary["bracket"] = deck["bracket"]

        if "hubs" in deck:
            summary["hubs"] = [h.get("name") for h in deck["hubs"]]

        return summary

    def extract_card_list(self, deck: Dict[str, Any]) -> List[Dict[str, Any]]:
        """Extract card list from deck data."""
        cards = []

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

                if "card" in card_data and "scryfall_id" in card_data["card"]:
                    card_info["scryfall_id"] = card_data["card"]["scryfall_id"]

                cards.append(card_info)

        return cards

    def _categorize_card(self, source: Dict, deck: Dict) -> str:
        """Determine card category."""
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


def cmd_search(args: Dict[str, Any]) -> int:
    """Execute search command."""
    api = MoxfieldAPI(
        api_key=args.get("api_key"),
        delay_ms=args.get("delay", 500),
        max_retries=args.get("max_retries", 3),
        verbose=args.get("verbose", False),
        user_agent=args.get("user_agent"),
        custom_headers=args.get("headers", {})
    )

    result = api.search_decks(args["url"])

    output_dir = Path(args["output_dir"])
    output_dir.mkdir(parents=True, exist_ok=True)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    raw_file = output_dir / f"search_{timestamp}.json"

    with open(raw_file, "w") as f:
        json.dump(result["raw_response"], f, indent=2)

    output = {
        "json": json.dumps({
            "deck_ids": result["deck_ids"],
            "pagination": result["pagination"],
            "raw_file": str(raw_file)
        })
    }

    print(json.dumps(output))
    return 0


def cmd_fetch_deck(args: Dict[str, Any]) -> int:
    """Execute fetch deck command."""
    api = MoxfieldAPI(
        api_key=args.get("api_key"),
        delay_ms=args.get("delay", 500),
        max_retries=args.get("max_retries", 3),
        verbose=args.get("verbose", False),
        user_agent=args.get("user_agent"),
        custom_headers=args.get("headers", {})
    )

    deck = api.fetch_deck(
        args["deck_id"],
        include_cards=args.get("include_cards", True)
    )

    output_dir = Path(args["output_dir"])
    output_dir.mkdir(parents=True, exist_ok=True)

    deck_file = output_dir / f"{args['deck_id']}.json"
    with open(deck_file, "w") as f:
        json.dump(deck, f, indent=2)

    output = {
        "json": json.dumps({
            "deck_id": args["deck_id"],
            "file": str(deck_file),
            "name": deck.get("name", "Unknown")
        })
    }

    print(json.dumps(output))
    return 0


def cmd_fetch_all(args: Dict[str, Any]) -> int:
    """Fetch multiple decks at once."""
    api = MoxfieldAPI(
        api_key=args.get("api_key"),
        delay_ms=args.get("delay", 500),
        max_retries=args.get("max_retries", 3),
        verbose=args.get("verbose", False),
        user_agent=args.get("user_agent"),
        custom_headers=args.get("headers", {})
    )

    output_dir = Path(args["output_dir"])
    output_dir.mkdir(parents=True, exist_ok=True)

    deck_ids = args.get("deck_ids", [])

    fetched_decks = []
    failed_decks = []

    for deck_id in deck_ids:
        try:
            deck = api.fetch_deck(
                deck_id,
                include_cards=args.get("include_cards", True)
            )

            deck_file = output_dir / f"{deck_id}.json"
            with open(deck_file, "w") as f:
                json.dump(deck, f, indent=2)

            fetched_decks.append({
                "deck_id": deck_id,
                "file": str(deck_file),
                "name": deck.get("name", "Unknown")
            })

            api._log(f"Fetched deck: {deck.get('name', deck_id)}")

        except Exception as e:
            api._log(f"Failed to fetch deck {deck_id}: {e}")
            failed_decks.append({"deck_id": deck_id, "error": str(e)})
            continue

    output = {
        "json": json.dumps({
            "fetched": fetched_decks,
            "failed": failed_decks,
            "total": len(deck_ids),
            "success_count": len(fetched_decks),
            "failed_count": len(failed_decks)
        })
    }

    print(json.dumps(output))
    return 0


def cmd_extract(args: Dict[str, Any]) -> int:
    """Execute extract command."""
    processor = DeckProcessor(verbose=args.get("verbose", False))

    decks_dir = Path(args["decks_dir"])
    output_dir = Path(args["output_dir"])
    output_dir.mkdir(parents=True, exist_ok=True)

    deck_files = list(decks_dir.glob("*.json"))
    all_decks = []
    all_cards = []
    all_summaries = []

    for deck_file in deck_files:
        try:
            with open(deck_file) as f:
                deck = json.load(f)

            all_decks.append(deck)

            summary = processor.extract_deck_summary(deck)
            summary["source_file"] = str(deck_file)
            all_summaries.append(summary)

            cards = processor.extract_card_list(deck)
            for card in cards:
                card["deck_id"] = summary.get("id")
                card["deck_name"] = summary.get("name")
            all_cards.extend(cards)

        except Exception as e:
            print(f"Error processing {deck_file}: {e}", file=sys.stderr)
            continue

    files_created = {}
    extract_format = args.get("format", "json")

    if extract_format in ["json", "both"]:
        decks_json = output_dir / "decks.json"
        with open(decks_json, "w") as f:
            json.dump(all_decks, f, indent=2)
        files_created["decks_json"] = str(decks_json)

        summaries_json = output_dir / "summaries.json"
        with open(summaries_json, "w") as f:
            json.dump(all_summaries, f, indent=2)
        files_created["summaries_json"] = str(summaries_json)

        cards_json = output_dir / "cards.json"
        with open(cards_json, "w") as f:
            json.dump(all_cards, f, indent=2)
        files_created["cards_json"] = str(cards_json)

    if extract_format in ["csv", "both"]:
        if all_summaries:
            summaries_csv = output_dir / "summaries.csv"
            with open(summaries_csv, "w", newline="") as f:
                f.write(processor.convert_to_csv(all_summaries))
            files_created["summaries_csv"] = str(summaries_csv)

        if all_cards:
            cards_csv = output_dir / "cards.csv"
            with open(cards_csv, "w", newline="") as f:
                f.write(processor.convert_cards_to_csv(all_cards))
            files_created["cards_csv"] = str(cards_csv)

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
    parser.add_argument("--json-args",
                        help="JSON-encoded arguments for the command")

    args = parser.parse_args()

    if args.json_args:
        # JSON mode - arguments passed as JSON
        try:
            config = json.loads(args.json_args)
        except json.JSONDecodeError as e:
            print(f"Error parsing JSON args: {e}", file=sys.stderr)
            return 1

        command = config.get("command")

        if command == "search":
            return cmd_search(config)
        elif command == "fetch-deck":
            return cmd_fetch_deck(config)
        elif command == "fetch-all":
            return cmd_fetch_all(config)
        elif command == "extract":
            return cmd_extract(config)
        else:
            print(f"Unknown command: {command}", file=sys.stderr)
            return 1
    else:
        # Legacy mode - show help
        parser.print_help()
        return 1


if __name__ == "__main__":
    sys.exit(main())
