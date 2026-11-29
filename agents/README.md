# Agents

Text shared by every agent host: global rules kept as plain Markdown, with no Nix dependency.
`home/tui/agents/rules.nix` only wires these files into place.

## Files

- `ltpi-rules.md`: global working rules. Linked out-of-store into every agent that reads rules from a
  fixed path, so an edit applies on the next session without a rebuild:

  | Agent      | Target                  |
  | ---------- | ----------------------- |
  | Pi         | `~/.pi/agent/AGENTS.md` |
  | Codex      | `~/.codex/AGENTS.md`    |
  | Cross-tool | `~/.agents/AGENTS.md`   |

  The wiring lives in `home/tui/agents/rules.nix`.

The source file is deliberately **not** named `AGENTS.md`. Pi scans the agent directory and every
ancestor of the working directory for that name, so a file called `AGENTS.md` here would be loaded
twice — once as the global rule file and once as project context — whenever a session runs inside
`agents/`.

## Not here

User skills stay in `~/.pi/agent/skills/` for now; only the rules are versioned in this repository.
