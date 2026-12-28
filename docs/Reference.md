# Reference

[Back to the README](../README.md)

- [How Setup Works](#how-setup-works)
- [Where the Toolkits Are Installed](#where-the-toolkits-are-installed)
- [Options](#options)
- [Files](#files)

## How Setup Works

`agenticMATLAB_setup`:

1. Asks which toolkits to set up, if you did not specify them. Shows the installed and latest versions of those
   toolkits, looks for a previous installation, and asks you to confirm the install or update. When you confirm, it removes the previous installation first. For details,
   see [Upgrade from a Previous Installation](Update-and-Uninstall.md#upgrade-from-a-previous-installation).
2. Downloads the Agentic Toolkit Installer and installs the toolkits and MCP servers. The installer
   always downloads all three toolkits; only the ones you chose are set up in your agents.
3. With `"matk"` or `"satk"`, adds the MATLAB MCP Server for Cursor in `~/.cursor/mcp.json`, when Cursor is installed, and for the Grok
   Build CLI in `~/.grok/config.toml` and for Devin in `~/.config/devin/mcp_config.json`, when they are
   installed. The entries are built from the installer's
   `state.yaml` the same way the installer builds the entries for the other agents. See
   [How the MCP Server Entries Are Set Up](Agents-and-MCP.md#how-the-mcp-server-entries-are-set-up).
4. Sets up the skills: the [required skill groups](Register-MATLAB-and-Simulink-Skills.md#choose-skill-groups-for-all-projects) of
   your toolkits, plus any groups you chose earlier. It runs the installer's `configure`, which sets up the skills
   and the MCP servers for every Claude Code, Codex, GitHub Copilot, and OpenCode installation it finds, and copies
   the same skills (and adds the Polyspace MCP Server) for Cursor, Grok Build, and Devin when they are installed. For
   details, see [Register Skills](Register-MATLAB-and-Simulink-Skills.md#where-skills-go).
5. Runs checks, prints a summary, and asks whether to choose skills for all your projects now, or to review the ones you
   have. If you agree, it runs `agenticMATLAB_registerSkills(Scope="user")`. It does not ask if no agent was set up,
   or without the MATLAB desktop.
6. Ends with the result: every agent as `Set up`, `Failed` (found, but something is missing), `Not found`, or
   `Left out` (the installer's agents, with `Agents="Cursor"`), the registered skills, the next steps, and every warning of the run with the
   step it came from. `agenticMATLAB_registerSkills` ends the same way.

Setup looks for the installer's agents the way the installer does (tested with v0.5.0):

| Agent | Found by |
|---|---|
| Claude Code, Codex | The `claude` or `codex` command |
| GitHub Copilot | The `copilot` command, or the user folder of VS Code or VS Code Insiders |
| OpenCode | Its settings folder, `~/.config/opencode`. If you just installed OpenCode, start it once first |

Every agent is set up only if it is installed on this computer. The installer skips the agents it does not
find, and `agenticMATLAB_setup` does the same for Cursor, Grok Build, and Devin. If you install an agent later, run `agenticMATLAB_setup`
or `agenticMATLAB_registerSkills` again.

The MATLAB that runs `agenticMATLAB_setup`, or the one you give with the `MatlabRoot` option, is the MATLAB
that gets the toolboxes. To use the toolkits with several MATLAB releases, run `agenticMATLAB_setup` from each of
them. The agents are set up the same way each time: they connect to whichever MATLAB session you share with
`shareMATLABSession()`.

If the installer does not find MATLAB, it installs no MATLAB toolboxes. `agenticMATLAB_setup` warns you when the
installer output does not show `Installing toolkits for R20xx`.

## Where the Toolkits Are Installed

The Agentic Toolkit Installer keeps the toolkits, the MATLAB MCP Server, and its records in one storage folder.
`agenticMATLAB_setup` prints it in step 4. You can also run the installer's `status` command and read the
`Storage:` line. By default, the storage folder is:

| Operating system | Default storage folder |
|---|---|
| Windows | `%APPDATA%\MathWorks\Agentic Toolkits\v1` |
| macOS | `~/Library/Application Support/MathWorks/Agentic Toolkits/v1` |
| Linux | `~/.MathWorks/AgenticToolkits/v1` |

Inside it:

| Path | Contents |
|---|---|
| `bin/matlab-mcp-server` (`bin\matlab-mcp-server.exe` on Windows) | The MATLAB MCP Server |
| `bin/polyspace-mcp-server` (`bin\polyspace-mcp-server.exe` on Windows) | The Polyspace MCP Server |
| `toolkits/matlab-agentic-toolkit/tools-catalog/matlab-core/tools.json` | The MATLAB desktop tools that the MCP server loads |
| `toolkits/simulink-agentic-toolkit/tools/tools.json` | The Simulink tools that the MCP server loads |
| `toolkits/<toolkit>/skills-catalog/<group>/<skill>/` | The skills. Each skill folder contains a `SKILL.md` file |
| `toolkits/<toolkit>/manifest.yaml` | The toolkit's skill groups. Groups marked `required: true` are always set up |
| `state.yaml` | What the installer installed and configured, including the toolkits and skill groups chosen last. The installer writes this file; do not edit it |

## Log Files and Older Installers

These scripts keep their own files in `~/.matlab-agentic-setup` (Windows: `%USERPROFILE%\.matlab-agentic-setup`):

| Path | Contents |
|------|----------|
| `agentic-toolkit-installer` (`.exe` on Windows) | The Agentic Toolkit Installer that setup downloaded last |
| `archive/` | Older versions of the installer, for example `agentic-toolkit-installer-v0.4.1`. When setup downloads a new version, the one it replaces is kept here. Also older versions of these scripts, for example `scripts-v0.5.0`: see [Update These Scripts](Update-and-Uninstall.md#update-these-scripts) |
| `logs/` | One log file for each run of `agenticMATLAB_setup` or `agenticMATLAB_registerSkills`, for example `2026-12-22_141530_agenticMATLAB_setup.log` |
| `logs/mathworks-installer-logs/` | The detailed logs that the MathWorks installer itself writes for `install` and `configure`. One run can create several. Look here if the installer failed: see [Which Log to Look At](Troubleshooting.md#which-log-to-look-at) |

A log file contains everything the run shows in the Command Window, and the error if it stopped with one. The run
prints the path of its log file at the start and at the end, and `info = agenticMATLAB_setup(___)` returns it as
`info.logFile`. The result table is in `info.agents`, and the warnings are in `info.warnings`. Log files contain folder paths, which usually include your user name: check them before you share them.

Nothing in `logs` or `archive` is deleted automatically. Each archived installer is about 25 MB. You can delete these
files at any time.

## Options

### `agenticMATLAB_setup`

```matlab
agenticMATLAB_setup                          % a window asks which toolkits
agenticMATLAB_setup(toolkits)
agenticMATLAB_setup(toolkits,Name=Value)
agenticMATLAB_setup(Name=Value)              % options, and the window
info = agenticMATLAB_setup(___)
```

`toolkits` is `"matk"` (MATLAB), `"satk"` (Simulink), `"patk"` or `"polyspace"` (Polyspace), an array of these, or
`"all"`. It has no default: without it a window asks, and where MATLAB has no desktop (`matlab -batch`) it is an error.

What each toolkit sets up in your agents:

| Toolkit | MCP server | Tool files of the `matlab` server | Skill groups that are always set up |
|---|---|---|---|
| `"matk"` | `matlab` | MATLAB | None |
| `"satk"` | `matlab` | Simulink | `model-based-design-core` |
| `"patk"` | `polyspace` | - | `polyspace-core`, `polyspace-static-core` |

| Option | Default | Description |
|--------|---------|-------------|
| `Agents` | `"all"` | Agents to set up. `"all"`: every supported agent on this computer. `"Cursor"`, `"GrokBuild"`, or `"Devin"`: skip the installer's agents (Claude Code, Codex, GitHub Copilot, OpenCode) and set up Cursor, Grok Build, and Devin, each one that is installed. The three values do the same. Naming one of the installer's agents sets up all agents, because the installer cannot be limited to one. |
| `MatlabRoot` | Current MATLAB (`matlabroot`) | MATLAB installation that gets the toolboxes. Must be R2023a or later. Passed to the installer as `--matlab-root`. |
| `DisableTelemetry` | `false` | To stop sending usage information to MathWorks, set this option to `true`. Passed to the installer as `--disable-telemetry`. For details, see [Data Collection](../README.md#data-collection). |
| `InstallerPath` | Latest release | Use an installer you already downloaded instead of downloading the latest release. |
| `SkipInstall` | `false` | To skip the install and only recheck the agents, skill groups, and tests, set this option to `true`. |
| `ReplaceSkillCopies` | `true` | When a folder in `~/.cursor/skills` has the same name as a MATLAB skill but no marker file, move it to `~/.cursor/skills-backup/` and copy the skill. When `false`, the folder is left alone and that skill is not copied. |
| `FixStartup` | `true` | Offer to comment out old Simulink Agentic Toolkit setup lines in `startup.m`. A backup is saved first. |
| `AskRegisterSkills` | `true` | At the end of setup, ask whether to choose skills for all your projects now. With `false`, setup still shows which skills are registered, but does not warn you if there are none. |
| `AgentFolders` | Saved folders, or none | Extra folders that contain the agents' commands (`claude`, `codex`, `copilot`, `cursor`, `grok`, `devin`), for agents that are not on the system PATH. They are searched first, and added to the front of the PATH that the MathWorks installer runs with. Saved for later runs and `agenticMATLAB_registerSkills`. A new value replaces the saved folders, and `[]` clears them. Without this option, setup searches only the usual install folders and the PATH. |
| `CheckForUpdate` | `true` | Before anything else, look for a newer version of these scripts and ask whether to update them. To stay on the version you have, set this option to `false`. With `matlab -batch`, setup only says that there is a newer version. |

For example:

```matlab
agenticMATLAB_setup(["matk","satk"],DisableTelemetry=true)
```

### `agenticMATLAB_registerSkills`

```matlab
agenticMATLAB_registerSkills(Name=Value)
```

| Option | Default | Description |
|--------|---------|-------------|
| `Scope` | Ask | Scope for the skill groups: `"user"` (available in all projects) or `"project"` (specific project folder only). When not given, a window asks; without the MATLAB desktop, `"user"`. |
| `ProjectFolder` | Current folder | Target folder for `"project"` scope. Ignored when `Scope` is `"user"`. |
| `SkillGroups` | Not set | Skill groups to set up, without the window, for example `["matlab-core","radar"]`: exactly these, plus the required ones. `[]` sets up only the required ones. A name that several of your toolkits have, such as `"control-systems"`, counts for all of them. In project scope, the project's extra groups. |
| `Choose` | `true` when the MATLAB desktop is running | To use the groups you chose last time without opening the selection window, set this option to `false`. |
| `Toolkits` | Toolkits you chose last time | Change the toolkits as well. Same values as `toolkits` in `agenticMATLAB_setup`. In user scope the choice is remembered; in project scope it counts for this run only. |
| `Source` | `"local"` | Where to read the skill groups: `"local"` (the installed toolkits; GitHub only if a toolkit's local files are missing) or `"github"` (the latest releases). |
| `ReplaceSkillCopies` | `true` | As for `agenticMATLAB_setup`. |
| `ShowBanner` | `true` | Show the title banner in the Command Window. |
| `AgentFolders` | Saved folders, or none | As for `agenticMATLAB_setup`. |

### How Your Choices Are Remembered

The window of `agenticMATLAB_setup` and the one of `agenticMATLAB_registerSkills` open with what you chose last time.
Your choices come from the first of these that exists:

1. The Agentic Toolkit Installer's own record, in its `state.yaml`. If you change toolkits or skill groups by running
   the installer yourself, these scripts pick that up, say what changed, and bring Cursor, Grok Build, and Devin in
   line. These scripts only read this file.
2. `~/.agents/chosenMatlabSkills.md`, which these scripts write on every run. It is used when the installer has no
   record: with `Agents="Cursor"`, or when none of the installer's agents is on this computer.

`chosenMatlabSkills.md` also lists every skill group and a history of new releases and skills. To change your groups,
use the window or `SkillGroups`: changes you make in the file can be lost.

### `agenticMATLAB_selfUpdate`

```matlab
agenticMATLAB_selfUpdate
agenticMATLAB_selfUpdate(CheckOnly=true)
result = agenticMATLAB_selfUpdate(___)
```

Updates these scripts, not the toolkits, to their latest release. See
[Update These Scripts](Update-and-Uninstall.md#update-these-scripts).

| Option | Default | Description |
|--------|---------|-------------|
| `CheckOnly` | `false` | Only show whether there is a newer version. |

`result` has the fields `installed` and `latest` (versions), `folder`, `archive` (where the replaced version is kept),
and `status`: `"updated"`, `"available"`, `"up to date"`, `"clone"`, or `"cancelled"`.

**Version numbers:** the first three numbers are the version of the MathWorks Agentic Toolkit Installer that the
scripts were written for, for example v0.5.0. A fourth number counts later releases of these scripts for the same
installer: v0.5.0.1 is newer than v0.5.0.

### Old Function Names

The functions were renamed in v0.5.0. The old names, `setupMatlabAgents` and `registerMatlabSkills`, no longer work:

| Before | Now |
|---|---|
| `setupMatlabAgents()` | `agenticMATLAB_setup` |
| `setupMatlabAgents("Cursor")` | `agenticMATLAB_setup(toolkits,Agents="Cursor")` |
| `setupMatlabAgents(IncludePolyspace=true)` | `agenticMATLAB_setup("all")` |
| `registerMatlabSkills` | `agenticMATLAB_registerSkills` |
| `registerMatlabSkills(IncludePolyspace=false)` | `agenticMATLAB_registerSkills(Toolkits=["matk","satk"])` |

## Files

| File | Description |
|------|-------------|
| `agenticMATLAB_setup.m` | Install or update the toolkits and set up all your agents. |
| `agenticMATLAB_registerSkills.m` | Set up skill groups for all agents, at user or project scope. |
| `agenticMATLAB_selfUpdate.m` | Update these scripts to their latest release. |
| `+agentSetup/` | The code these scripts use. Keep it in the same folder as the scripts. |
| `tests/` | Tests: `addpath("tests")`, then `runAgentSetupTests`. They change nothing outside temporary folders. In the GitHub repository only: the release download leaves out `tests/` and `.github/`. |

To add support for another agent, see [Add an Agent](Add-an-Agent.md).
