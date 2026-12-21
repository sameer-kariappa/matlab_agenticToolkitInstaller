# Troubleshooting

[Back to the README](../README.md)

- [Common Problems](#common-problems)
- [Known Issues and Limitations](#known-issues-and-limitations)

## Common Problems

| Problem | Solution |
|---|---|
| `shareMATLABSession`, `satk_doctor`, or the MCP tools fail with "Undefined function" | Restart MATLAB after setup, so that the toolboxes the installer added are on the path. If the problem continues, the installer did not find MATLAB: see the next row. |
| Setup warns that the installer output does not show `Installing toolkits for R20xx`, or the output shows `Unable to find MATLAB` | The installer did not find MATLAB, so it installed no MATLAB toolboxes. Run `setupMatlabAgents(MatlabRoot="<matlabroot>")` with your MATLAB installation folder, not its `bin` folder. |
| `setupMatlabAgents` or `registerMatlabSkills` is "Undefined" | MATLAB is not in the folder that contains these scripts. Change to that folder, or add it to the MATLAB path. See [Update These Scripts](Update-and-Uninstall.md#update-these-scripts). |
| A tool call fails with `no valid MATLAB environments found` | No MATLAB session is shared, and the MCP server cannot find MATLAB to start one. This is common on macOS. Run `shareMATLABSession()` in MATLAB first. See [How the MCP Server Entries Are Set Up](Agents-and-MCP.md#how-the-mcp-server-entries-are-set-up). |
| The agent does not see the MATLAB tools | Restart your agent after setup. In Cursor, check that the `matlab` MCP server is enabled in Cursor Settings. In Claude Code, run `claude mcp list`. In Grok Build, run `grok mcp list` or `grok inspect`. In Devin, run `devin mcp list`, and in Devin Desktop start a new chat. |
| Setup stops in step 4 because of a previous installation | Run the installer once yourself in a terminal, then run `setupMatlabAgents` again with `SkipInstall=true`. See [Upgrade from a Previous Installation](Update-and-Uninstall.md#upgrade-from-a-previous-installation). |
| Skills from an update are missing | Run `registerMatlabSkills` again, and run `registerMatlabSkills(Scope="project")` in projects with project-scope skill groups. |
| An agent has no MATLAB skills or MCP server | Without Simulink, choose at least one skill group with `registerMatlabSkills`: with none, the installer's `configure` is not run. Only installed agents are set up. If you installed the agent after setup, run `registerMatlabSkills(Choose=false)` or `setupMatlabAgents()` again. If it is installed, check that its command (`claude`, `codex`, `copilot`, `cursor`, `grok`, or `devin`) runs in a terminal. If the command is not on the PATH, see the next row. |
| Setup reports an agent as "not found", but it is installed and works through your company's portal (for example a managed AI developer portal) | The agent's command is not on the system PATH, so neither setup nor the MathWorks installer can find it. Find the folder that contains the command (`claude`, `codex`, `copilot`, `cursor`, `grok`, or `devin`; on Windows `.exe` or `.cmd`), and run `setupMatlabAgents(AgentFolders="<that folder>")`. The folder is saved for later runs. If the portal starts the agent under a different command name, or manages the agent's settings itself, `AgentFolders` cannot help: ask your IT team to add the MATLAB MCP server and skills through the portal. Ask your IT team before you set up an agent that a portal manages. |
| macOS blocks the MATLAB MCP Server | Gatekeeper quarantine. Setup clears it; if it comes back, run `xattr -d com.apple.quarantine "<storage folder>/bin/matlab-mcp-server"`. See [Where the Toolkits Are Installed](Reference.md#where-the-toolkits-are-installed). |
| Tool calls time out | Increase the MCP tool timeout in your agent's settings. See [Tool Timeout](Agents-and-MCP.md#tool-timeout). |
| The agent lists the `matlab` server twice | The server is registered at more than one scope, or an entry from a previous installation remains. Keep one `matlab` entry. |
| The agent lists the skills twice | The agent also reads another agent's skills folder. See [Known Issues and Limitations](#known-issues-and-limitations). |
| Skills are set up but do not trigger reliably | Too many or overlapping skill groups are set up. Run `registerMatlabSkills` and choose fewer groups, or invoke the skill by name. |
| `satk_initialize` prints a deprecation warning, or `satk_doctor` warns about legacy `setupAgenticToolkit` files | Leftovers from an earlier setup. Remove `satk_initialize` from `startup.m` and your scripts. For the files, see [Migrate from a Previous Installation](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md). |
| Setup reports it could not uninstall the **MathWorks Agentic Toolkit Setup** or **MATLAB MCP Core Server Toolbox** add-on | The installer no longer uninstalls old add-ons, so remove it with the Add-On Manager in MATLAB, then run `setupMatlabAgents()` again. |
| On Linux, MATLAB code runs but no MATLAB desktop or figure windows appear | The agent does not pass the `DISPLAY` environment variable to the MATLAB MCP server. Add `DISPLAY` to the environment of the `matlab` MCP server entry, as your agent's MCP settings allow, then restart the agent. |
| The installer says a skill folder "already exists and is not managed by MathWorks" | A folder with the same name as a MATLAB skill, but without the `.mathworks-managed` marker, is in that agent's skills folder. Run `setupMatlabAgents()` again: it moves such folders to `skills-backup`. Or move or rename the folder yourself. |
| The agent's Polyspace tools say "Polyspace is not installed or could not be found" | The Polyspace MCP server looks in the `MW_MCP_SERVER_POLYSPACE_ROOT` environment variable, then on the PATH. Set one of them, then restart the agent. In Cursor, Grok Build, or Devin, run `registerMatlabSkills` again instead: it writes the Polyspace folder into their settings. See [Polyspace](Agents-and-MCP.md#polyspace). |
| Setup cannot download the installer | Check your internet connection and proxy, then run setup again. Or download the installer for your system from the [Agentic Toolkit Installer releases](https://github.com/matlab/agentic-toolkit-installer/releases) and run `setupMatlabAgents(InstallerPath="<downloaded file>")`. |

## Known Issues and Limitations

- When the skills are also set up for Claude Code or Codex, skills might appear twice in Cursor, because
  Cursor can also load `~/.claude/skills` and `~/.codex/skills`. To avoid this, turn off **Cursor Settings >
  Chat > Third-Party Imports > Include Third-Party Plugins, Skills, and Other Configs**. For details, see
  [Cursor skill directories](https://cursor.com/docs/skills#skill-directories).
- Devin lists the skills more than once when they are also set up for Claude Code, Cursor, Codex, or GitHub
  Copilot, because it loads those agents' skills too. To avoid this, see
  [Skills that appear more than once](Agents-and-MCP.md#skills-that-appear-more-than-once).
- On Windows and Linux, setup finds Devin by its `devin` command only. If only Devin Desktop is installed,
  install the Devin CLI too, or give its folder with `AgentFolders`.
- The installer's `configure` sets up every supported agent it finds (Claude Code, Codex, GitHub Copilot,
  OpenCode). It cannot be limited to one of them.
- By default, only the MATLAB and Simulink toolkits are set up in your agents. The installer (v0.5.0 and later)
  downloads the Polyspace Agentic Toolkit to its storage folder for everyone, but `setupMatlabAgents` and
  `registerMatlabSkills` set it up only with `IncludePolyspace=true`. Otherwise, if Polyspace was set up in your
  agents earlier, they remove its skills from every agent, and its MCP server from Cursor, Grok Build, and Devin.
  Claude Code, Codex, GitHub Copilot, and OpenCode keep the `polyspace` MCP server entry: once the installer has
  registered it, its `configure` adds it back every time it runs (installer v0.5.0), and the installer has no
  command to remove one server. To remove it, run the installer's
  [`uninstall`](https://github.com/matlab/agentic-toolkit-installer#uninstall) command and then
  `setupMatlabAgents` again. See [Polyspace](Agents-and-MCP.md#polyspace).
- Checking for the latest releases uses the GitHub API, which allows 60 unauthenticated requests per hour.
  Each check uses 4 requests, or 5 with `IncludePolyspace=true`. If a check fails, `registerMatlabSkills` uses the installed toolkits instead.
- MCP servers are registered at user scope only, as in the Agentic Toolkit Installer.
- The installer's `configure` always adds the Model-Based Design Core skills, even without Simulink. So when
  no skill group is chosen at all, `registerMatlabSkills` does not run it, and Claude Code, Codex, GitHub
  Copilot, and OpenCode keep their current skills and MCP server entry. See
  [Register MATLAB and Simulink Skills](Register-MATLAB-and-Simulink-Skills.md#choose-skill-groups-for-all-projects).
- After an update to MATK-2026.12.b or later, MATLAB can list two MATLAB Agentic Toolkit toolboxes: "MATLAB
  Agentic Toolkit" and the earlier "MATLAB Agentic Toolkit: MATLAB Core Tools". MathWorks renamed the toolkit's
  MATLAB package, and the installer leaves the old one in place. They work the same, so you can ignore it. To
  keep only the new one, run the installer's
  [`uninstall`](https://github.com/matlab/agentic-toolkit-installer#uninstall) command and then
  `setupMatlabAgents` again. `setupMatlabAgents` does not remove the old toolbox itself, because it belongs to
  the current installer.
- `setupMatlabAgents` cannot set MATLAB MCP Server arguments such as `--matlab-display-mode`, because the
  installer has no non-interactive option for them yet.
- The Agentic Toolkit Installer cannot remove a previous installation when it runs non-interactively, and
  since v0.5.0 it never uninstalls old MATLAB add-ons. `setupMatlabAgents` removes it from MATLAB first,
  including the old add-ons; if the installer still finds something, you run the
  installer once in a terminal. See
  [Upgrade from a Previous Installation](Update-and-Uninstall.md#upgrade-from-a-previous-installation) and
  [matlab/agentic-toolkit-installer#12](https://github.com/matlab/agentic-toolkit-installer/issues/12).
