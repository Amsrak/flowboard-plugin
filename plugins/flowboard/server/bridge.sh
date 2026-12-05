#!/bin/sh
# Flowboard for Claude Code: relays MCP messages between Claude Code (one JSON
# message per line, on standard input and output) and Flowboard's agent server,
# which listens on this Mac alone, at http://127.0.0.1:<port>/mcp.
#
# It uses only what comes with macOS: /bin/sh, /usr/bin/curl and /usr/bin/plutil.
# It talks to nothing but Flowboard on this Mac. Messages are handled one at a
# time, in order.
#
# With no token configured, it pairs: the first time Flowboard refuses a
# request, it asks Flowboard to pair, Flowboard shows the designer a code to
# allow, and the token Flowboard then gives it is kept in
# ~/Library/Application Support/Flowboard Agent, readable by this user alone.

port="${FLOWBOARD_PORT:-47321}"
case "$port" in '' | *[!0-9]*) port=47321 ;; esac
url="http://127.0.0.1:$port/mcp"

not_running="Flowboard isn't open, or agents are turned off. Open Flowboard and turn on Settings ▸ Agents ▸ Let AI agents work on open documents, then try again."
wrong_token="Flowboard refused the access token. Copy the token from Flowboard ▸ Settings ▸ Agents, then in Claude Code run /plugin, choose flowboard and configure it with that token."
client="Claude Code"
pair_wait="${FLOWBOARD_PAIR_WAIT:-60}"
case "$pair_wait" in '' | *[!0-9]*) pair_wait=60 ;; esac
token_dir="$HOME/Library/Application Support/Flowboard Agent"
token_file="$token_dir/token-$port"
pending=""

# The token reaches curl in a file only this user can read, not on curl's
# command line, where other programs on the Mac could see it.
umask 077
headers=$(/usr/bin/mktemp -t flowboard) || exit 1
trap '/bin/rm -f "$headers"' EXIT
trap 'exit 0' HUP INT TERM
# The token it was given when it paired, if it has one; otherwise the one configured.
if [ -r "$token_file" ]; then
  token=$(/usr/bin/tr -d '\r\n' <"$token_file")
else
  token=$(printf '%s' "$FLOWBOARD_TOKEN" | /usr/bin/tr -d '\r\n')
fi

write_headers() {
  printf 'Authorization: Bearer %s\nContent-Type: application/json\nAccept: application/json, text/event-stream\n' "$token" >"$headers"
}
write_headers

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

# Sends the message $1 to Flowboard; sets $status and $answer.
send() {
  # -q skips ~/.curlrc, and --noproxy keeps a proxy setting from routing
  # this Mac's own traffic elsewhere.
  response=$(printf '%s' "$1" | /usr/bin/curl -q -s --noproxy '*' --max-time 120 \
    -H @"$headers" --data-binary @- -w '\n%{http_code}' "$url")
  status=$(printf '%s' "$response" | /usr/bin/tail -n 1)
  answer=$(printf '%s' "$response" | /usr/bin/sed '$d')
}

# Pairs with Flowboard: asks (or keeps asking, if a request is still waiting),
# then waits up to $pair_wait seconds for the designer to choose Allow. On
# success $token is set and kept; otherwise $pair_message says why.
pair() {
  if [ -z "$pending" ]; then
    reply=$(printf '{"client":%s}' "$(json_string "$client")" | /usr/bin/curl -q -s --noproxy '*' --max-time 10 \
      -H 'Content-Type: application/json' --data-binary @- -w '\n%{http_code}' "http://127.0.0.1:$port/pair")
    reply_status=$(printf '%s' "$reply" | /usr/bin/tail -n 1)
    reply_body=$(printf '%s' "$reply" | /usr/bin/sed '$d')
    case "$reply_status" in
    200) ;;
    429)
      pair_message="Flowboard already has requests to pair waiting. Answer them in Flowboard, then ask again."
      return 1
      ;;
    *)
      pair_message="$wrong_token"
      return 1
      ;;
    esac
    pending=$(field "$reply_body" request)
    pair_code=$(field "$reply_body" code)
    case "$pending" in '' | *[!A-Za-z0-9_-]*) pending="" pair_message="$wrong_token" && return 1 ;; esac
  fi
  waited=0
  while :; do
    state=$(/usr/bin/curl -q -s --noproxy '*' --max-time 10 "http://127.0.0.1:$port/pair/$pending")
    case "$(field "$state" status)" in
    approved)
      token=$(field "$state" token)
      pending=""
      /bin/mkdir -p "$token_dir" && printf '%s\n' "$token" >"$token_file"
      write_headers
      return 0
      ;;
    denied)
      pending=""
      pair_message="Flowboard wasn't allowed to pair with $client. To try again, ask again and choose Allow in Flowboard."
      return 1
      ;;
    waiting) ;;
    *)
      pending=""
      pair_message="The request to pair with Flowboard ran out of time. Ask again, and choose Allow in Flowboard when it asks."
      return 1
      ;;
    esac
    if [ "$waited" -ge "$pair_wait" ]; then
      pair_message="Flowboard is asking whether $client may work on your designs, with the code $pair_code. Choose Allow in Flowboard, then ask again."
      return 1
    fi
    /bin/sleep 1
    waited=$((waited + 1))
  done
}

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in *[![:space:]]*) ;; *) continue ;; esac

  send "$line"
  # Refused: pair with Flowboard, then send it again.
  if [ "$status" = 401 ] || [ "$status" = 403 ]; then
    if pair; then send "$line"; else refused="$pair_message"; fi
  else
    refused=""
  fi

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
    fail "$id" "${refused:-$wrong_token}"
  else
    fail "$id" "Flowboard answered $status. $(printf '%s' "$answer" | /usr/bin/head -c 300)"
  fi
done
