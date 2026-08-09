#!/usr/bin/env bash
# shellcheck shell=bash

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s\n' "$value"
}

read_config_value() {
  local key="$1" config="$2" line value
  [ -f "$config" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      "$key":*)
        value="${line#*:}"
        trim "$value"
        return 0
        ;;
    esac
  done < "$config"
  return 1
}

read_whitelist() {
  local config="$1" line in_list=0
  [ -f "$config" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      whitelist:)
        in_list=1
        continue
        ;;
      profiles:)
        in_list=0
        continue
        ;;
    esac
    if [ "$in_list" -eq 1 ]; then
      case "$line" in
        "  - "*)
          line="${line#  - }"
          line="$(trim "$line")"
          [ -n "$line" ] && printf '%s\n' "$line"
          ;;
      esac
    fi
  done < "$config"
}

read_profile_endpoint() {
  local profile="$1" config="$2" line key value in_profiles=0
  [ -f "$config" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      profiles:)
        in_profiles=1
        continue
        ;;
    esac
    if [ "$in_profiles" -eq 1 ]; then
      case "$line" in
        "  "*:*)
          key="${line#  }"
          key="${key%%:*}"
          key="$(trim "$key")"
          if [ "$key" = "$profile" ]; then
            value="${line#*:}"
            trim "$value"
            return 0
          fi
          ;;
      esac
    fi
  done < "$config"
  return 1
}

safe_relative_path() {
  local path="$1"
  case "$path" in
    ""|/*|*..*|*//*|*/) return 1 ;;
    *) return 0 ;;
  esac
}
