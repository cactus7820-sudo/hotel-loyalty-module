#!/usr/bin/env bash
set -euo pipefail
pg_dumpall --globals-only > roles_and_privileges.sql
pg_dump -Fc -d hotel_loyalty -f hotel_loyalty_$(date +%F).dump
