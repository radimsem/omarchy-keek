#!/usr/bin/env bash
# Shoots the README hero: puts demo sessions in the bar state, shows the
# keek workspace, grabs a region, then restores both.
set -euo pipefail

usage() {
  echo "usage: ${0##*/} [-g REGION] [-s SCALE] [-d SECONDS] <out.png>" >&2
  echo "  -g  grim region, default \"0,0 584x484\"" >&2
  echo "  -s  grim scale, default 2" >&2
  echo "  -d  wait SECONDS instead of pressing Enter" >&2
  exit 2
}

region="0,0 584x484"
scale=2
delay=""
while getopts g:s:d: opt; do
  case $opt in
    g) region=$OPTARG ;;
    s) scale=$OPTARG ;;
    d) delay=$OPTARG ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 1 ]] || usage
out=$1

if [[ -z ${XDG_RUNTIME_DIR:-} ]]; then
  echo "XDG_RUNTIME_DIR is not set." >&2
  exit 1
fi
dir=$XDG_RUNTIME_DIR/keek
bar=$dir/bar.json
if [[ -e $bar ]]; then
  echo "$bar exists, so keek may have live sessions. Close them, or restart keek if none are open, and retry." >&2
  exit 1
fi

fixture=$(dirname "$(readlink -f "$0")")/demo/bar.json
lua_quote() {
  jq -rn --arg s "$1" '
    "\"" + ($s | explode | map(
      if . == 92 then "\\\\"
      elif . == 34 then "\\\""
      elif . == 10 then "\\n"
      elif . == 13 then "\\r"
      elif . < 32 or . == 127 then
        "\\" + (if . < 10 then "00" elif . < 100 then "0" else "" end) + tostring
      else [.] | implode
      end
    ) | add // "") + "\""
  '
}
focus() {
  local ws
  ws=$(lua_quote "$1")
  hyprctl eval "hl.dispatch(hl.dsp.focus({ workspace = $ws }))" >/dev/null
}

payload=""
tmp=""
target=""
made_dir=""
restore() {
  trap - EXIT
  # Leave a bar.json that keek wrote in the meantime alone.
  if [[ -n $payload ]] && cmp -s "$bar" <(printf '%s\n' "$payload") 2>/dev/null; then
    rm -f "$bar"
  fi
  [[ -z $tmp ]] || rm -f "$tmp"
  [[ -z $made_dir ]] || rmdir "$dir" 2>/dev/null || true
  [[ -z $target ]] || focus "$target" || true
}
trap restore EXIT
trap 'exit 130' INT TERM

active=$(hyprctl activeworkspace -j)
id=$(jq -r '.id' <<<"$active")
name=$(jq -r '.name' <<<"$active")
if ((id > 0)); then target=$id; else target=name:$name; fi

# The widget counts elapsed time from opened_at, so a fixed date would read
# hours. The offsets in seconds, one per session, give 2:20, 3:52 and 3:01.
payload=$(jq --argjson ago '[140, 232, 181]' '
  .sessions |= (to_entries | map(.value + {opened_at: (now - ($ago[.key] // 0) | floor | todate)}))
' "$fixture")

[[ -d $dir ]] || made_dir=1
mkdir -p "$dir"
tmp=$(mktemp "$dir/.bar.XXXXXX")
printf '%s\n' "$payload" >"$tmp"
mv "$tmp" "$bar"
tmp=""

focus "name:keek"

if [[ -n $delay ]]; then
  echo "Click the keek button. Capturing in $delay s."
  sleep "$delay"
else
  read -rp "Click the keek button, then press Enter. "
fi

grim -s "$scale" -g "$region" "$out"
echo "Saved $out"
