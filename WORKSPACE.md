# DeepSeek fuer Codex und Claude Code im Workspace

Dieses Checkout stellt DeepSeek als Provider fuer die vorhandenen Agent-Clients
bereit. Normale Codex- und Claude-Code-Sessions bleiben unveraendert.

- Codex nutzt Moon Bridge und das Profil `moonbridge`.
- Claude Code nutzt den offiziellen Anthropic-kompatiblen DeepSeek-Endpoint.
- Beide Wege laden zusaetzlich
  `/root/projects/agent-rules/provider-deepseek.md`.

## Secret

Lege den DeepSeek API-Key hier ab:

```bash
mkdir -p /root/projects/secrets/deepseek
chmod 700 /root/projects/secrets/deepseek
printf '%s' 'sk-...' > /root/projects/secrets/deepseek/api_key
chmod 600 /root/projects/secrets/deepseek/api_key
```

## Codex-Profil erzeugen

```bash
cd /root/projects/tools/moon-bridge
bash scripts/generate_codex_moonbridge_profile.sh
```

Das schreibt `~/.codex/moonbridge.config.toml` und laesst
`~/.codex/config.toml` unangetastet.
Der Generator entfernt den von Moon Bridge automatisch ausgegebenen
`deepwiki`-MCP-Block, damit das Profil nur den Modell-Provider umstellt.
Der DeepSeek-Provider-Layer wird als Codex `developer_instructions` eingebettet.

## Proxy starten

```bash
cd /root/projects/tools/moon-bridge
bash scripts/start_deepseek_codex_bridge.sh
```

## Codex mit Moon Bridge starten

In einem zweiten Terminal:

```bash
cd /root/projects
codex --profile moonbridge
```

## Claude Code mit DeepSeek

```bash
cd /root/projects
tools/moon-bridge/scripts/start_deepseek_claude_code.sh
```

Der Launcher behaelt die aktive Root-`CLAUDE.md` und ergaenzt nur fuer diese
Session den DeepSeek-Provider-Layer per `--append-system-prompt`.

## Verifikation ohne Modellkosten

```bash
cd /root/projects
python3 tools/_workspace/validate_deepseek_agent_bindings.py
tools/moon-bridge/scripts/start_deepseek_claude_code.sh --dry-run
```

## Endpoint-Verifikation

```bash
curl -s http://127.0.0.1:38440/v1/models
```

Ein echter `/v1/responses` Test braucht einen gueltigen DeepSeek API-Key und
kann Provider-Kosten verursachen.
