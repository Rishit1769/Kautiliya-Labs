# shellcheck shell=bash
# Safe loader and validator for Kautiliya Labs local configuration.
# The configuration file is parsed as KEY=VALUE lines and never sourced.

kl_config_error() {
  printf 'configuration error: %s\n' "$*" >&2
  exit 78
}

_kl_config_strip_quotes() {
  local v="$1"
  case "$v" in
    \"*\") v="${v#\"}"; v="${v%\"}"; printf '%s' "$v" ;;
    \'*\') v="${v#\'}"; v="${v%\'}"; printf '%s' "$v" ;;
    *) printf '%s' "$v" ;;
  esac
}

_kl_config_validate_token() {
  local name="$1" value="$2"
  [ -n "$value" ] || kl_config_error "missing required setting: $name"
  case "$value" in
    *'<'*|*'>'*|*CHANGE_ME*|*PLACEHOLDER*)
      kl_config_error "value for $name still contains a placeholder; edit configs/local.env" ;;
  esac
  [[ "$value" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] \
    || kl_config_error "invalid value for $name (allowed: letters, digits, dot, underscore, hyphen; must not start with punctuation)"
}

kl_load_local_config() {
  local root="${1:-}"
  local cfg line key val lineno
  if [ -z "$root" ]; then
    root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
  fi
  cfg="${KAUTILIYA_CONFIG_FILE:-$root/configs/local.env}"
  if [ ! -e "$cfg" ]; then
    kl_config_error "local configuration file not found: $cfg (create it from configs/kautiliya.env.example and chmod 600)"
  fi
  [ -f "$cfg" ] || kl_config_error "local configuration path is not a regular file: $cfg"
  [ -r "$cfg" ] || kl_config_error "local configuration file is not readable: $cfg"

  local f_staging_alias="" f_remote_host="" f_remote_dir="" f_expected_user="" f_expected_hostname=""
  lineno=0
  while IFS= read -r line || [ -n "$line" ]; do
    lineno=$((lineno + 1))
    line="${line%$'\r'}"
    case "$line" in
      ''|'#'*) continue ;;
    esac
    case "$line" in
      *=*) key="${line%%=*}"; val="${line#*=}" ;;
      *) kl_config_error "invalid syntax at line $lineno in $cfg (expected KEY=VALUE)" ;;
    esac
    val="$(_kl_config_strip_quotes "$val")"
    case "$key" in
      KAUTILIYA_STAGING_ALIAS) f_staging_alias="$val" ;;
      KAUTILIYA_REMOTE_HOST) f_remote_host="$val" ;;
      KAUTILIYA_REMOTE_DIR) f_remote_dir="$val" ;;
      KAUTILIYA_EXPECTED_REMOTE_USER) f_expected_user="$val" ;;
      KAUTILIYA_EXPECTED_REMOTE_HOSTNAME) f_expected_hostname="$val" ;;
      *) kl_config_error "unknown key '$key' at line $lineno in $cfg" ;;
    esac
  done < "$cfg"

  # Environment variables take precedence over file values (useful for tests/overrides).
  KAUTILIYA_STAGING_ALIAS="${KAUTILIYA_STAGING_ALIAS:-$f_staging_alias}"
  KAUTILIYA_REMOTE_HOST="${KAUTILIYA_REMOTE_HOST:-$f_remote_host}"
  KAUTILIYA_REMOTE_DIR="${KAUTILIYA_REMOTE_DIR:-$f_remote_dir}"
  KAUTILIYA_EXPECTED_REMOTE_USER="${KAUTILIYA_EXPECTED_REMOTE_USER:-$f_expected_user}"
  KAUTILIYA_EXPECTED_REMOTE_HOSTNAME="${KAUTILIYA_EXPECTED_REMOTE_HOSTNAME:-$f_expected_hostname}"

  _kl_config_validate_token "KAUTILIYA_STAGING_ALIAS" "$KAUTILIYA_STAGING_ALIAS"
  _kl_config_validate_token "KAUTILIYA_REMOTE_HOST" "$KAUTILIYA_REMOTE_HOST"
  _kl_config_validate_token "KAUTILIYA_EXPECTED_REMOTE_USER" "$KAUTILIYA_EXPECTED_REMOTE_USER"
  _kl_config_validate_token "KAUTILIYA_EXPECTED_REMOTE_HOSTNAME" "$KAUTILIYA_EXPECTED_REMOTE_HOSTNAME"

  [ -n "$KAUTILIYA_REMOTE_DIR" ] || kl_config_error "missing required setting: KAUTILIYA_REMOTE_DIR"
  case "$KAUTILIYA_REMOTE_DIR" in
    *'<'*|*'>'*|*CHANGE_ME*|*PLACEHOLDER*)
      kl_config_error "value for KAUTILIYA_REMOTE_DIR still contains a placeholder; edit configs/local.env" ;;
    /*) ;;
    *) kl_config_error "invalid value for KAUTILIYA_REMOTE_DIR (must be an absolute path)" ;;
  esac
  case "$KAUTILIYA_REMOTE_DIR" in
    *[!A-Za-z0-9._/@:+-]*)
      kl_config_error "invalid value for KAUTILIYA_REMOTE_DIR (contains unsupported whitespace or characters)" ;;
  esac
  export KAUTILIYA_STAGING_ALIAS KAUTILIYA_REMOTE_HOST KAUTILIYA_REMOTE_DIR \
    KAUTILIYA_EXPECTED_REMOTE_USER KAUTILIYA_EXPECTED_REMOTE_HOSTNAME
}
