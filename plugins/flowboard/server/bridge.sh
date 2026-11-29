#!/bin/sh
# Flowboard for Claude Code: relays MCP messages between Claude Code (one JSON
# message per line, on standard input and output) and Flowboard's agent server,
# which listens on this Mac alone, at http://127.0.0.1:<port>/mcp.
#
# It uses only what comes with macOS: /bin/sh, /usr/bin/curl and /usr/bin/plutil.
# It talks to nothing but Flowboard on this Mac, and keeps nothing.
# Messages are handled one at a time, in order.

port="${FLOWBOARD_PORT:-47321}"
case "$port" in '' | *[!0-9]*) port=47321 ;; esac
url="http://127.0.0.1:$port/mcp"

not_running="Flowboard isn't open, or agents are turned off. Open Flowboard and turn on Settings ▸ Agents ▸ Let AI agents work on open documents, then try again."
wrong_token="Flowboard refused the access token. Copy the token from Flowboard ▸ Settings ▸ Agents, then in Claude Code run /plugin, choose flowboard and configure it with that token."

# The token reaches curl in a file only this user can read, not on curl's
# command line, where other programs on the Mac could see it.
umask 077
headers=$(/usr/bin/mktemp -t flowboard) || exit 1
trap '/bin/rm -f "$headers"' EXIT
trap 'exit 0' HUP INT TERM
token=$(printf '%s' "$FLOWBOARD_TOKEN" | /usr/bin/tr -d '\r\n')
printf 'Authorization: Bearer %s\nContent-Type: application/json\nAccept: application/json, text/event-stream\n' "$token" >"$headers"

# A JSON string holding $1.
json_string() {
  printf '"%s"' "$(printf '%s' "$1" | /usr/bin/sed 's/\\/\\\\/g; s/"/\\"/g')"
}

# Reads the value at key path $2 of the JSON message $1.
field() {
  printf '%s' "$1" | /usr/bin/plutil -extract "$2" raw -o - - 2>/dev/null
}

fail() {
  printf '{"jsonrpc":"2.0","id":%s,"error":{"code":-32000,"message":%s}}\n' "$1" "$(json_string "$2")"
}

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in *[![:space:]]*) ;; *) continue ;; esac

  # -q skips ~/.curlrc, and --noproxy keeps a proxy setting from routing
  # this Mac's own traffic elsewhere.
  response=$(printf '%s' "$line" | /usr/bin/curl -q -s --noproxy '*' --max-time 120 \
    -H @"$headers" --data-binary @- -w '\n%{http_code}' "$url")
  status=$(printf '%s' "$response" | /usr/bin/tail -n 1)
  answer=$(printf '%s' "$response" | /usr/bin/sed '$d')

  case "$status" in
  200)
    [ -n "$answer" ] && printf '%s\n' "$answer"
    continue
    ;;
  202) continue ;;
  esac

  # Flowboard didn't answer. Requests get an answer from here; notifications
  # (no id) don't.
  case "$(printf '%s' "$line" | /usr/bin/plutil -type id - 2>/dev/null)" in
  string) id=$(json_string "$(field "$line" id)") ;;
  integer | float) id=$(field "$line" id) ;;
  *) continue ;;
  esac
  method=$(field "$line" method)

  if [ "$status" = 000 ]; then
    case "$method" in
    initialize)
      # Introduce ourselves, so Claude Code keeps the connection and reaches
      # Flowboard on the next request once it is open.
      version=$(field "$line" params.protocolVersion) || version=2025-06-18
      printf '{"jsonrpc":"2.0","id":%s,"result":{"protocolVersion":%s,"capabilities":{"tools":{}},"serverInfo":{"name":"Flowboard","version":"1.0.0"},"instructions":%s}}\n' \
        "$id" "$(json_string "$version")" "$(json_string "$not_running")"
      ;;
    tools/list) printf '{"jsonrpc":"2.0","id":%s,"result":{"tools":[]}}\n' "$id" ;;
    ping) printf '{"jsonrpc":"2.0","id":%s,"result":{}}\n' "$id" ;;
    *) fail "$id" "$not_running" ;;
    esac
  elif [ "$status" = 401 ] || [ "$status" = 403 ]; then
    fail "$id" "$wrong_token"
  else
    fail "$id" "Flowboard answered $status. $(printf '%s' "$answer" | /usr/bin/head -c 300)"
  fi
done
