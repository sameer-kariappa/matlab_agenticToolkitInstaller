# Agents and the MATLAB MCP Server

[Back to the README](../README.md)

- [Connect to a MATLAB Session](#connect-to-a-matlab-session)
- [Codex and GitHub Copilot](#codex-and-github-copilot)
- [Grok Build](#grok-build)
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

## Codex and GitHub Copilot

`setupMatlabAgents()` sets up Codex and GitHub Copilot through the Agentic Toolkit Installer, the same way as
Claude Code. You can also run the installer yourself in a terminal (`agentic-toolkit-installer install`); see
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

`setupMatlabAgents()` sets up xAI's [Grok Build](https://github.com/xai-org/grok-build) CLI (`grok`) when it finds
it in `~/.grok/bin` or on the system path, the same way as Cursor. To set up only Cursor and Grok Build, without
the installer's agents, run `setupMatlabAgents("GrokBuild")` or `setupMatlabAgents("Cursor")`: both set up
each of the two that is installed.

- The MATLAB MCP Server as a `[mcp_servers.matlab]` table in `~/.grok/config.toml`. The rest of the file is
  kept, and a backup is saved first.
- The skills as copies in `~/.grok/skills`, marked `.mathworks-managed`, and in `<project>/.grok/skills` for
  project-level skills.

Grok Build also reads MCP servers from `~/.claude.json` and `~/.cursor/mcp.json`, and skills from Claude Code's and
Cursor's skills folders, so it also finds the toolkits when only Claude Code or Cursor is set up. Its own
`config.toml` entry takes priority. To see what Grok Build loaded, run `grok inspect` or `grok mcp list` in a
terminal.

A `grok` command from the unrelated npm package `@vibe-kit/grok-cli` is not detected as Grok Build.

## Tool Timeout

Many MATLAB operations, such as simulations and test suites, take longer than the default tool timeout of some
agents. If your agent has a tool timeout setting for MCP servers, increase it, for example to 600 seconds.

## How the MCP Server Entries Are Set Up

Every agent gets the same `matlab` MCP server entry:

- For Claude Code, Codex, and GitHub Copilot, the Agentic Toolkit Installer's `configure` writes the entry.
  `configure` runs every time `setupMatlabAgents` or `registerMatlabSkills` sets up skills, and it replaces the
  `matlab` entry each time. Changes you make to that entry by hand are lost.
- For Cursor and Grok Build, `setupMatlabAgents` builds the entry the same way, from the installer's `state.yaml`: the MATLAB MCP
  Server, its tool files (`tools.json`), any server arguments recorded there, and `--disable-telemetry` when you
  turned telemetry off.

The entries do not include `--matlab-root`. Your agent connects to the MATLAB session you share with
`shareMATLABSession()`, whatever its release. If no session is shared, the MCP server starts the first MATLAB it
finds on the system path.

The MATLAB MCP Server has more arguments, such as `--matlab-display-mode` and `--matlab-session-mode`. The
installer asks for them only when you run it interactively in a terminal; `setupMatlabAgents` runs it
non-interactively, so the server uses their defaults: MATLAB opens with its desktop, and the server connects to a
shared session, or starts a new one if none is shared.
