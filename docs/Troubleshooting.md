# Troubleshooting

[Back to the README](../README.md)

- [Which Log to Look At](#which-log-to-look-at)
- [Common Problems](#common-problems)
- [Known Issues and Limitations](#known-issues-and-limitations)

## Which Log to Look At

1. Start with the newest file in `~/.matlab-agentic-setup/logs`. It contains everything the run showed in the
   Command Window, with the warnings listed again at the end.
2. If the MathWorks installer itself failed, for example while downloading or installing a toolkit, look in
   `~/.matlab-agentic-setup/logs/mathworks-installer-logs`. Open the files with about the same date and time as the
   run: one run can create several.

On Windows, the folder is `%USERPROFILE%\.matlab-agentic-setup\logs`. Logs contain folder paths, which usually
include your user name: check them before you share them. For more, see
[Log Files and Older Installers](Reference.md#log-files-and-older-installers).

## Common Problems

| Problem | Solution |
|---|---|
| `shareMATLABSession`, `satk_doctor`, or the MCP tools fail with "Undefined function" | Restart MATLAB after setup, so that the toolboxes the installer added are on the path. If the problem continues, the installer did not find MATLAB: see the next row. |
| Setup warns that the installer output does not show `Installing toolkits for R20xx`, or the output shows `Unable to find MATLAB` | The installer did not find MATLAB, so it installed no MATLAB toolboxes. Run `agenticMATLAB_setup(toolkits,MatlabRoot="<matlabroot>")` with your MATLAB installation folder, not its `bin` folder. |
| `agenticMATLAB_setup` or `agenticMATLAB_registerSkills` is "Undefined" | MATLAB is not in the folder that contains these scripts. Change to that folder, or add it to the MATLAB path. See [Update These Scripts](Update-and-Uninstall.md#update-these-scripts). |
| A tool call fails with `no valid MATLAB environments found` | No MATLAB session is shared, and the MCP server cannot find MATLAB to start one. This is common on macOS. Run `shareMATLABSession()` in MATLAB first. See [How the MCP Server Entries Are Set Up](Agents-and-MCP.md#how-the-mcp-server-entries-are-set-up). |
| The agent does not see the MATLAB tools | Restart your agent after setup. In Cursor, check that the `matlab` MCP server is enabled in Cursor Settings. In Claude Code, run `claude mcp list`. In Grok Build, run `grok mcp list` or `grok inspect`. In Devin, run `devin mcp list`, and in Devin Desktop start a new chat. |
| Setup stops in step 4 because of a previous installation | Run the installer once yourself in a terminal, then run `agenticMATLAB_setup` again with `SkipInstall=true`. See [Upgrade from a Previous Installation](Update-and-Uninstall.md#upgrade-from-a-previous-installation). |
| `agenticMATLAB_setup` says "Say which toolkits to set up" | MATLAB is running without its desktop, so there is no window to ask in. Specify the toolkits, for example `agenticMATLAB_setup(["matk","satk"])`. |
| MATLAB does not recognize `setupMatlabAgents` or `registerMatlabSkills`, or they stop with an error | The functions were renamed in v0.5.0. If the old files are still in your folder, delete them. See [Old Function Names](Reference.md#old-function-names). |
| Skills from an update are missing | Run `agenticMATLAB_registerSkills` again, and run `agenticMATLAB_registerSkills(Scope="project")` in projects with project-scope skill groups. |
| An agent has no MATLAB skills or MCP server | Check that the toolkit is one you chose: run `agenticMATLAB_setup` and look at the window. Only installed agents are set up. If you installed the agent after setup, run `agenticMATLAB_registerSkills(Choose=false)` or `agenticMATLAB_setup` again. If it is installed, check that its command (`claude`, `codex`, `copilot`, `cursor`, `grok`, or `devin`) runs in a terminal. If the command is not on the PATH, see the next row. |
| Setup reports an agent as "not found", but it is installed and works through your company's portal (for example DevAI) | The agent's command is not on the system PATH, so neither setup nor the MathWorks installer can find it. Find the folder that contains the command (`claude`, `codex`, `copilot`, `cursor`, `grok`, or `devin`; on Windows `.exe` or `.cmd`), and run `agenticMATLAB_setup(toolkits,AgentFolders="<that folder>")`. The folder is saved for later runs. If you already saved a folder, give both, because a new value replaces the saved ones: `AgentFolders=["<saved folder>","<that folder>"]`. If the portal starts the agent under a different command name, or manages the agent's settings itself, `AgentFolders` cannot help: ask your IT team to add the MATLAB MCP server and skills through the portal. Ask your IT team before you set up an agent that a portal manages. |
| macOS blocks the MATLAB MCP Server | Gatekeeper quarantine. Setup clears it; if it comes back, run `xattr -d com.apple.quarantine "<storage folder>/bin/matlab-mcp-server"`. See [Where the Toolkits Are Installed](Reference.md#where-the-toolkits-are-installed). |
| Tool calls time out | Increase the MCP tool timeout in your agent's settings. See [Tool Timeout](Agents-and-MCP.md#tool-timeout). |
| The agent lists the `matlab` server twice | The server is registered at more than one scope, or an entry from a previous installation remains. Keep one `matlab` entry. |
| The agent lists the skills twice | The agent also reads another agent's skills folder. See [Known Issues and Limitations](#known-issues-and-limitations). |
| Skills are set up but do not trigger reliably | Too many or overlapping skill groups are set up. Run `agenticMATLAB_registerSkills` and choose fewer groups, or invoke the skill by name. |
| `satk_initialize` prints a deprecation warning, or `satk_doctor` warns about legacy `setupAgenticToolkit` files | Leftovers from an earlier setup. Remove `satk_initialize` from `startup.m` and your scripts. For the files, see [Migrate from a Previous Installation](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md). |
| Setup reports it could not uninstall the **MathWorks Agentic Toolkit Setup** or **MATLAB MCP Core Server Toolbox** add-on | The installer no longer uninstalls old add-ons, so remove it with the Add-On Manager in MATLAB, then run `agenticMATLAB_setup` again. |
| On Linux, MATLAB code runs but no MATLAB desktop or figure windows appear | The agent does not pass the `DISPLAY` environment variable to the MATLAB MCP server. Add `DISPLAY` to the environment of the `matlab` MCP server entry, as your agent's MCP settings allow, then restart the agent. |
| The installer says a skill folder "already exists and is not managed by MathWorks" | A folder with the same name as a MATLAB skill, but without the `.mathworks-managed` marker, is in that agent's skills folder. Run `agenticMATLAB_setup` again: it moves such folders to `skills-backup`. Or move or rename the folder yourself. |
| The agent's Polyspace tools say "Polyspace is not installed or could not be found" | The Polyspace MCP server looks in the `MW_MCP_SERVER_POLYSPACE_ROOT` environment variable, then on the PATH. Set one of them, then restart the agent. In Cursor, Grok Build, or Devin, run `agenticMATLAB_registerSkills` again instead: it writes the Polyspace folder into their settings. See [Polyspace](Agents-and-MCP.md#polyspace). |
| OpenCode is installed, but "Not found" | The installer looks for its settings folder, `~/.config/opencode`, which OpenCode makes when it starts. Start OpenCode once, then run setup again. |
| Setup says "Could not check for a newer version of these scripts" | MATLAB could not reach GitHub, for example because of a proxy. Setup continues with the version you have. To update by hand, [download the release](../README.md#download) into a new folder. |
| `agenticMATLAB_selfUpdate` cannot write in the folder, or cannot replace a file | The folder is read-only, or another program has the file open. Your present version is still there. Close the other program, or [download the release](../README.md#download) into a folder of your own. |
| Setup cannot download the installer | Check your internet connection and proxy, then run setup again. Or download the installer for your system from the [Agentic Toolkit Installer releases](https://github.com/matlab/agentic-toolkit-installer/releases) and run `agenticMATLAB_setup(toolkits,InstallerPath="<downloaded file>")`. |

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
- The installer (v0.5.0 and later) downloads all three toolkits to its storage folder for everyone, whichever ones
  you choose. Only the ones you choose are set up in your agents.
- Some skill group names are in both the MATLAB and the Simulink toolkit. They can only be set up together, because
  the installer's `--skill-group` option takes a name without a toolkit.
- Checking for the latest releases uses the GitHub API, which allows 60 unauthenticated requests per hour.
  Each check uses one request for each toolkit you choose, plus one or two. If a check fails, `agenticMATLAB_registerSkills` uses the installed toolkits instead.
- MCP servers are registered at user scope only, as in the Agentic Toolkit Installer.
- After an update to MATK-2026.12.b or later, MATLAB can list two MATLAB Agentic Toolkit toolboxes: "MATLAB
  Agentic Toolkit" and the earlier "MATLAB Agentic Toolkit: MATLAB Core Tools". MathWorks renamed the toolkit's
  MATLAB package, and the installer leaves the old one in place. They work the same, so you can ignore it. To
  keep only the new one, run the installer's
  [`uninstall`](https://github.com/matlab/agentic-toolkit-installer#uninstall) command and then
  `agenticMATLAB_setup` again. `agenticMATLAB_setup` does not remove the old toolbox itself, because it belongs to
  the current installer.
- `agenticMATLAB_setup` cannot set MATLAB MCP Server arguments such as `--matlab-display-mode`, because the
  installer has no non-interactive option for them yet.
- The Agentic Toolkit Installer cannot remove a previous installation when it runs non-interactively, and
  since v0.5.0 it never uninstalls old MATLAB add-ons. `agenticMATLAB_setup` removes it from MATLAB first,
  including the old add-ons; if the installer still finds something, you run the
  installer once in a terminal. See
  [Upgrade from a Previous Installation](Update-and-Uninstall.md#upgrade-from-a-previous-installation) and
  [matlab/agentic-toolkit-installer#12](https://github.com/matlab/agentic-toolkit-installer/issues/12).
