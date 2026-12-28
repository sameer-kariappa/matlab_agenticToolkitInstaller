# Agents and MCP Servers

[Back to the README](../README.md)

- [Connect to a MATLAB Session](#connect-to-a-matlab-session)
- [Tools Your Agent Lists](#tools-your-agent-lists)
- [Codex, GitHub Copilot, and OpenCode](#codex-github-copilot-and-opencode)
- [Grok Build](#grok-build)
- [Devin](#devin)
- [Polyspace](#polyspace)
- [Other Agents](#other-agents)
- [Tool Timeout](#tool-timeout)
- [How the MCP Server Entries Are Set Up](#how-the-mcp-server-entries-are-set-up)

## Connect to a MATLAB Session

By default, your agent creates a new MATLAB session when you call it. To connect your agent to an existing
MATLAB session, run this command in that session:

```matlab
shareMATLABSession()
```

If you are running multiple MATLAB sessions, the agent connects to the MATLAB session where you most
recently ran this command. You can also add this command to your
[`startup.m`](https://www.mathworks.com/help/matlab/ref/startup.html) file. For details, see
[MATLAB MCP Server](https://github.com/matlab/matlab-mcp-server/tree/main#arguments).

> [!TIP]
> Keep your agent's working folder and the MATLAB current folder the same.

## Tools Your Agent Lists

When you ask your agent to list its MCP tools, the `matlab` server shows:

- With `"matk"` or `"satk"`, the MATLAB tools, such as `evaluate_matlab_code` and `run_matlab_test_file`.
- With `"satk"`, also the Simulink tools, such as `model_overview` and `model_read`.
- On MATLAB R2025a or later, the MATLAB desktop tools `read_matlab_desktop` and `control_matlab_desktop`. On earlier
  releases they are not available.

Which tools appear depends on your MATLAB release and on the toolkit versions.

## Codex, GitHub Copilot, and OpenCode

`agenticMATLAB_setup` sets up Codex, GitHub Copilot, and OpenCode (v2) through the Agentic Toolkit Installer
(v0.5.0 or later for OpenCode), the same way as Claude Code. For OpenCode, either the CLI or the OpenCode desktop app
is enough: the installer writes the MCP server entry in `~/.config/opencode/opencode.json` and the skills in
`~/.config/opencode/skills`. You can also run the installer yourself in a terminal (`agentic-toolkit-installer install`); see
the [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer) documentation.

For Codex, you can tune two settings in the `[mcp_servers.matlab]` section of `~/.codex/config.toml`:

- On Windows, add `env_vars = ["WINDIR"]`. Codex removes environment variables from MCP server processes, and
  Simulink needs `WINDIR`.
- For long MATLAB operations, such as test suites and simulations, add `tool_timeout_sec = 600` or higher. See
  [Tool Timeout](#tool-timeout).

For details, see
[Configuration and Troubleshooting](https://github.com/matlab/matlab-agentic-toolkit/blob/main/Configuration_and_Troubleshooting.md)
in the MATLAB Agentic Toolkit.

## Grok Build

`agenticMATLAB_setup` sets up xAI's [Grok Build](https://github.com/xai-org/grok-build) CLI (`grok`) when it finds
it in `~/.grok/bin` or on the system path, the same way as Cursor. To set up only Cursor, Grok Build, and Devin,
without the installer's agents, run `agenticMATLAB_setup(toolkits,Agents="GrokBuild")`. `Agents="Cursor"` and
`Agents="Devin"` do the same: each sets up every one of the three that is installed.

- The MATLAB MCP Server as a `[mcp_servers.matlab]` table in `~/.grok/config.toml`. The rest of the file is
  kept, and a backup is saved first.
- The skills as copies in `~/.grok/skills`, marked `.mathworks-managed`, and in `<project>/.grok/skills` for
  project-level skills.

Grok Build also reads MCP servers from `~/.claude.json` and `~/.cursor/mcp.json`, and skills from Claude Code's and
Cursor's skills folders, so it also finds the toolkits when only Claude Code or Cursor is set up. Its own
`config.toml` entry takes priority. To see what Grok Build loaded, run `grok inspect` or `grok mcp list` in a
terminal.

A `grok` command from the unrelated npm package `@vibe-kit/grok-cli` is not detected as Grok Build.

## Devin

`agenticMATLAB_setup` sets up [Devin](https://devin.ai) the same way as Cursor, when it finds the Devin CLI
(`devin`, version 3000.3 or later) or Devin Desktop. Devin Desktop runs its own copy of the Devin agent, which
reads the same files as the CLI, so both get the same setup:

- The MATLAB MCP Server as the `matlab` entry in `~/.config/devin/mcp_config.json` (on Windows,
  `%APPDATA%\devin\mcp_config.json`). Other servers are kept, and a backup is saved first.
- The skills as copies in `~/.config/devin/skills` (on Windows, `%APPDATA%\devin\skills`), marked
  `.mathworks-managed`, and in `<project>/.devin/skills` for project-level skills.

Setup looks for the `devin` command in `~/.local/bin` (on Windows, `%LOCALAPPDATA%\devin\bin`), where Devin's
install script puts it, and on the system path, which includes Homebrew's. When only Devin Desktop is installed,
it finds the agent inside `Devin.app` on macOS.

Devin versions before 3000.3 keep MCP servers in `config.json` instead of `mcp_config.json`. Update Devin, then
run setup again.

### Skills that appear more than once

By default, Devin also loads the skills and MCP servers of Claude Code, Cursor, Codex, and GitHub Copilot. When
those agents are set up too, Devin lists each MATLAB skill more than once, with the agent's name in front, for
example `/claude:matlab-debug-code` and `/cursor:matlab-debug-code`. The `matlab` MCP server appears once:
Devin's own entry replaces the ones it loads from other agents.

Setup does not change this setting, and prints a note when it applies. To load only Devin's own copies, add
this line inside the outer braces of `~/.config/devin/config.json` (on Windows, `%APPDATA%\devin\config.json`):

```json
"read_config_from": { "claude": false, "cursor": false, "codex": false, "copilot": false }
```

This also stops Devin from loading your own skills, rules, and MCP servers from those agents. For details, see
[Configuration Import](https://docs.devin.ai/cli/reference/configuration/read-config-from) in the Devin
documentation.

To see what Devin loaded, run `devin mcp list` and `devin skills list` in a terminal, in your project folder.

## Polyspace

To set up the [Polyspace Agentic Toolkit](https://github.com/mathworks/polyspace-agentic-toolkit), include `"patk"`
in the toolkits, or select Polyspace in the window:

```matlab
agenticMATLAB_setup("patk")     % Polyspace only
agenticMATLAB_setup("all")      % MATLAB, Simulink, and Polyspace
```

You need Polyspace as You Code, Bug Finder, Code Prover, or Polyspace Test, R2025a or later, on this computer.
Setup looks for Polyspace and warns you if it is not found. It continues either way, but the Polyspace tools do
not work until Polyspace is installed.

Every agent gets the MCP server `polyspace` and the Polyspace skills. With Polyspace only, the agents do not get
the `matlab` server. As for MATLAB, the installer sets up Claude
Code, Codex, GitHub Copilot, and OpenCode, and these scripts set up Cursor, Grok Build, and Devin.

| Skill group | Set up |
|---|---|
| `polyspace-core`, `polyspace-static-core` | Always, with Polyspace set up |
| `polyspace-as-you-code`, `polyspace-bug-finder`, `polyspace-code-prover`, `polyspace-test` | Your choice in the `agenticMATLAB_registerSkills` window. The first time, the groups of the products found on this computer are chosen. |

How the Polyspace MCP server finds Polyspace:

- **Cursor, Grok Build, and Devin**: the entry names the Polyspace folder that the script found
  (`--polyspace-root`). If you install Polyspace later or move to another release, run the script again.
- **Claude Code, Codex, GitHub Copilot, and OpenCode**: the installer's entry names no folder, so the server uses the
  `MW_MCP_SERVER_POLYSPACE_ROOT` environment variable, then the PATH. If Polyspace is installed but in neither, the
  script warns you and shows the folder to add.

To remove Polyspace from your agents, run setup again without it, or, if you do not want to update the toolkits,
run for example `agenticMATLAB_registerSkills(Toolkits=["matk","satk"])`. This removes the Polyspace skills and the
`polyspace` MCP server from every agent.

## Other Agents

For agents that these scripts do not set up, including Gemini CLI and Sourcegraph Amp, see the
[manual installation guide](https://github.com/sameer-kariappa/matlab_agenticToolkits_manualInstall) or MathWorks'
[Manual Coding Agent Setup](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Manual-Coding-Agent-Setup.md).
To add support for an agent to these scripts, see [Add an Agent](Add-an-Agent.md).

## Tool Timeout

Many MATLAB operations, such as simulations and test suites, take longer than the default tool timeout of some
agents. If your agent has a tool timeout setting for MCP servers, increase it, for example to 600 seconds.

## How the MCP Server Entries Are Set Up

With the MATLAB or Simulink toolkit, every agent gets the same `matlab` MCP server entry:

- For Claude Code, Codex, GitHub Copilot, and OpenCode, the Agentic Toolkit Installer's `configure` writes the entry.
  `configure` runs every time `agenticMATLAB_setup` or `agenticMATLAB_registerSkills` sets up skills, and it replaces the
  `matlab` entry each time. Changes you make to that entry by hand are lost.
- For Cursor, Grok Build, and Devin, `agenticMATLAB_setup` builds the entry the same way, from the installer's `state.yaml`: the MATLAB MCP
  Server, the tool files (`tools.json`) of your toolkits, any server arguments recorded there, and `--disable-telemetry` when you
  turned telemetry off.

The entries do not include `--matlab-root`. Your agent connects to the MATLAB session you share with
`shareMATLABSession()`, whatever its release. If no session is shared, the MCP server starts the first MATLAB it
finds on the system path.

The MATLAB MCP Server has more arguments, such as `--matlab-display-mode` and `--matlab-session-mode`. The
installer asks for them only when you run it interactively in a terminal; `agenticMATLAB_setup` runs it
non-interactively, so the server uses their defaults: MATLAB opens with its desktop, and the server connects to a
shared session, or starts a new one if none is shared.
