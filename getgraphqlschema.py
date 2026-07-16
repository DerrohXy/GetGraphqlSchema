#!/usr/bin/env python3

"""
Download a GraphQL schema via introspection and save it as a .graphql SDL file.

Requirements:
    pip install requests graphql-core
"""

import json
import sys
from pathlib import Path

import requests
from graphql import build_client_schema, get_introspection_query, print_schema


def download_schema(endpoint: str, destination: str):
    introspection_query = get_introspection_query(
        descriptions=True,
        specified_by_url=True,
        directive_is_repeatable=True,
        schema_description=True,
        input_value_deprecation=True,
    )

    try:
        response = requests.post(
            endpoint,
            json={"query": introspection_query},
            headers={"Content-Type": "application/json"},
            timeout=60,
        )
        response.raise_for_status()
    except requests.RequestException as e:
        raise RuntimeError(f"Failed to connect to GraphQL endpoint: {e}")

    try:
        payload = response.json()
    except json.JSONDecodeError:
        raise RuntimeError("Server did not return valid JSON.")

    if "errors" in payload:
        raise RuntimeError(
            f"GraphQL introspection failed:\n"
            f"{json.dumps(payload['errors'], indent=2)}"
        )

    if "data" not in payload:
        raise RuntimeError("Response does not contain introspection data.")

    try:
        schema = build_client_schema(payload["data"])
        schema_sdl = print_schema(schema)
    except Exception as e:
        raise RuntimeError(f"Failed to build schema from introspection data: {e}")

    dest = Path(destination)
    if dest.suffix.lower() != ".graphql":
        dest = dest.with_suffix(".graphql")

    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(schema_sdl, encoding="utf-8")

    print(f"Schema successfully saved to:\n{dest.resolve()}")


def main():
    print("=== GraphQL Schema Downloader ===")
    endpoint = input("GraphQL endpoint URL: ").strip()
    destination = input("Destination file (e.g. schema.graphql): ").strip()

    if not endpoint:
        print("Error: Endpoint URL is required.", file=sys.stderr)
        sys.exit(1)

    if not destination:
        print("Error: Destination file is required.", file=sys.stderr)
        sys.exit(1)

    try:
        download_schema(endpoint, destination)
    except Exception as e:
        print(f"\nError: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
