#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$HOME/.codex}"
PLUGIN_VERSION="1.0.770"
PLUGIN_ID="computer-use@openai-bundled"
PLUGIN_DIR="$TARGET/plugins/cache/openai-bundled/computer-use/$PLUGIN_VERSION"
CLIENT_PATH="$PLUGIN_DIR/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient"
CONFIG_FILE="$TARGET/config.toml"
export CLIENT_PATH

mkdir -p "$TARGET/plugins/cache/openai-bundled/computer-use"
rsync -a "$SCRIPT_DIR/files/plugins/cache/openai-bundled/computer-use/$PLUGIN_VERSION" "$TARGET/plugins/cache/openai-bundled/computer-use/"

if [[ ! -f "$CONFIG_FILE" ]]; then
  touch "$CONFIG_FILE"
fi

cp "$CONFIG_FILE" "$CONFIG_FILE.bak.$(date +%Y%m%d-%H%M%S)"

tmp="$(mktemp)"
perl -0pe '
  BEGIN {
    $client = $ENV{"CLIENT_PATH"};
    $notify = "notify = [\"$client\", \"turn-ended\"]\n";
    $plugin = "[plugins.\"computer-use\@openai-bundled\"]\nenabled = true\n";
    $market = "[marketplaces.openai-bundled]\nlast_updated = \"2026-05-06T01:43:51Z\"\nsource_type = \"local\"\nsource = \"/Applications/Codex.app/Contents/Resources/plugins/openai-bundled\"\n";
  }

  s/^notify\s*=\s*\[[^\n]*Computer Use\.app[^\n]*\]\n//mg;
  s/\n?\[plugins\."computer-use\@openai-bundled"\]\n(?:[^\[]|\[(?![A-Za-z0-9_.-]))*?enabled\s*=\s*(?:true|false)\n//s;
  s/\n?\[marketplaces\.openai-bundled\]\n(?:[^\[]|\[(?![A-Za-z0-9_.-]))*?(?=\n\[|\z)//s;

  $_ = $notify . $_ unless $_ =~ /^notify\s*=/m;
  $_ .= "\n" unless /\n\z/;
  $_ .= "\n$plugin";
  $_ .= "\n$market";
' "$CONFIG_FILE" > "$tmp"
mv "$tmp" "$CONFIG_FILE"

if ! grep -Fq "notify = [\"$CLIENT_PATH\", \"turn-ended\"]" "$CONFIG_FILE"; then
  echo "Failed to patch notify path in $CONFIG_FILE" >&2
  exit 1
fi

chmod +x "$CLIENT_PATH" 2>/dev/null || true
chmod +x "$PLUGIN_DIR/Codex Computer Use.app/Contents/MacOS/SkyComputerUseService" 2>/dev/null || true

echo "Installed $PLUGIN_ID $PLUGIN_VERSION into $TARGET"
echo "Patched $CONFIG_FILE and saved a timestamped backup next to it."
