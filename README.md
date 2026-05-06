# Codex Computer Use Plugin Install

This package contains the `computer-use@openai-bundled` plugin files copied from:

`/Users/pcstyle/.codex/plugins/cache/openai-bundled/computer-use/1.0.770`

It installs the local bundled Computer Use plugin directly into a Codex config directory. This can make the plugin available on machines or accounts where the in-app marketplace does not currently expose it, including cases where marketplace availability differs by region.

It also includes reference copies of the changed config/state files under `reference-config/`. The installer does not overwrite those state files.

## Install

```sh
./install.sh
```

To install into a different Codex home:

```sh
./install.sh /path/to/.codex
```

The installer copies the plugin bundle and patches `config.toml` with:

```toml
notify = ["/path/to/.codex/plugins/cache/openai-bundled/computer-use/1.0.770/Codex Computer Use.app/Contents/SharedSupport/SkyComputerUseClient.app/Contents/MacOS/SkyComputerUseClient", "turn-ended"]

[plugins."computer-use@openai-bundled"]
enabled = true

[marketplaces.openai-bundled]
last_updated = "2026-05-06T01:43:51Z"
source_type = "local"
source = "/Applications/Codex.app/Contents/Resources/plugins/openai-bundled"
```

The installer saves a timestamped backup of the existing `config.toml` before editing.

## Notes

- The bundled plugin is proprietary OpenAI software copied from a local Codex installation.
- The installer only copies files and patches `config.toml`.
- Restart Codex after installing so plugin discovery reloads.
