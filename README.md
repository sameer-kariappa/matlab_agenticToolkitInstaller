# MATLAB and Simulink Agentic Toolkits for Cursor, Claude Code, Codex, and GitHub Copilot

![Install, choose skills, share MATLAB, then connect your agent](docs/workflow.svg)

Run MATLAB&reg; and Simulink&reg; with these AI coding agents:

1. [Cursor](https://cursor.com)
2. [Claude Code](https://claude.com/product/claude-code), including the Code tab in the Claude desktop app
3. [OpenAI Codex](https://openai.com/codex/)
4. [GitHub Copilot](https://github.com/features/copilot) (Copilot CLI and Copilot in Visual Studio Code)

This repository uses the MathWorks [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer)
to set up these toolkits for your agent, from MATLAB:

- [MATLAB Agentic Toolkit (GitHub)](https://github.com/matlab/matlab-agentic-toolkit) — provides agent skills for MATLAB
- [Simulink Agentic Toolkit (GitHub)](https://github.com/matlab/simulink-agentic-toolkit) — provides agent skills for Simulink
- [MATLAB MCP Server (GitHub)](https://github.com/matlab/matlab-mcp-server) — connects agents to MATLAB and Simulink

> [!NOTE]
> The preferred way to install and configure the toolkits is MathWorks' own installer and configurator,
> [github.com/matlab/agentic-toolkit-installer](https://github.com/matlab/agentic-toolkit-installer).
> This repository runs that installer from MATLAB for Claude Code, Codex, and GitHub Copilot, and sets up
> Cursor, which the installer does not support yet, the same way the installer sets up the others. When the
> installer supports Cursor, the setup stays the same.
>
> For other agents, such as Devin, see the
> [manual installation guide](https://github.com/sameer-kariappa/matlab_agenticToolkits_manualInstall).

## Table of Contents

- [Requirements](#requirements)
- [Get Started](#get-started)
- [Where Skills Go](#where-skills-go)
- [Where the Toolkits Are Installed](#where-the-toolkits-are-installed)
- [Connect to a MATLAB Session](#connect-to-a-matlab-session)
- [Verify](#verify)
- [Update the Toolkits](#update-the-toolkits)
- [Upgrade from a Previous Installation](#upgrade-from-a-previous-installation)
- [Options](#options)
- [Uninstall](#uninstall)
- [Troubleshooting](#troubleshooting)
- [Known Issues and Limitations](#known-issues-and-limitations)
- [Data Collection](#data-collection)
- [Security Considerations](#security-considerations)
- [Licensing and Usage](#licensing-and-usage)
- [Contact Support](#contact-support)

## Requirements

- MATLAB R2023a or later, for both MATLAB-only and Simulink setups. This applies to the MATLAB that runs
  these scripts and to the MATLAB installation you set up with the `MatlabRoot` option. Earlier releases are
  not supported.
- One or more supported AI coding agents:
  - [Cursor](https://cursor.com)
  - [Claude Code](https://claude.com/product/claude-code), or the Code tab in the Claude desktop app
  - [OpenAI Codex](https://openai.com/codex/)
  - [GitHub Copilot](https://github.com/features/copilot) CLI, or Copilot in Visual Studio Code
- Supported platforms:
  - Windows (x64)
  - Linux (x64)
  - macOS (Intel or Apple Silicon)

## Get Started

### Download This Repository

You do not need to clone this repository. Download the latest release as a ZIP file instead:

1. Open the [latest release](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/latest).
   Under **Assets**, click **Source code (zip)**.
2. Extract the ZIP file to a folder of your choice. This creates a folder named after the release, such as
   `matlab_agenticToolkitInstaller-1.0.0`.

In MATLAB, add the extracted folder to the path and save the path, so that it is available every time
MATLAB starts:

```matlab
addpath("<extracted folder>")
savepath
```

### Install the Toolkits

To install the toolkits and set up all your coding agents, run this command in MATLAB:

```matlab
setupMatlabAgents()
```

To set up Cursor only, run `setupMatlabAgents("Cursor")` instead.

Before you run it, close your coding agents and any other MATLAB sessions. The installer adds toolboxes to
MATLAB, and MATLAB sessions that are running pick them up only after a restart.

`setupMatlabAgents`:

1. Shows the installed and latest versions of the toolkits, looks for a previous installation, and asks you to
   confirm the install or update. When you confirm, it removes the previous installation first. For details,
   see [Upgrade from a Previous Installation](#upgrade-from-a-previous-installation).
2. Downloads the Agentic Toolkit Installer and installs the MATLAB Agentic Toolkit, the Simulink Agentic
   Toolkit, and the MATLAB MCP Server.
3. Adds the MATLAB MCP Server for Cursor in `~/.cursor/mcp.json`, when Cursor is installed.
4. Sets up the skills: the required skill groups (MATLAB Core, and Model-Based Design Core when Simulink is
   installed) plus any groups you chose earlier. It runs the installer's `configure`, which sets up the skills
   and the MATLAB MCP Server for every Claude Code, Codex, and GitHub Copilot installation it finds, and copies
   the same skills for Cursor when Cursor is installed. For details, see [Where Skills Go](#where-skills-go).
5. Runs checks, prints a summary, and offers to run `registerMatlabSkills`.

Every agent is set up only if it is installed on this computer. The installer skips the agents it does not
find, and `setupMatlabAgents` does the same for Cursor. If you install an agent later, run `setupMatlabAgents()`
or `registerMatlabSkills` again.

When setup finishes, [restart MATLAB and run `satk_doctor`](#restart-matlab-and-check-the-setup) before you
verify the setup.

If the installer does not find MATLAB, it installs no MATLAB toolboxes. `setupMatlabAgents` warns you when the
installer output does not show `Installing toolkits for R20xx`.

### Choose Skill Groups

If you did not choose skill groups at the end of setup, run this command:

```matlab
registerMatlabSkills
```

In the window that opens, select the skill groups to enable at **user scope**, which makes them available in
all projects, then click **Register these skills**. `registerMatlabSkills` sets up the chosen groups, plus the
required groups, for every agent. To change your choices later, run `registerMatlabSkills` again.

The core groups, MATLAB Core (`matlab-core`) and, when Simulink is installed, Model-Based Design Core
(`model-based-design-core`), are always set up and cannot be cleared in the window. Since MATK-2026.12.a, the
Agentic Toolkit Installer treats MATLAB Core as optional; these scripts keep it always on.

<img src="docs/registerSkillsApp.png" alt="Skill group selection window opened by registerMatlabSkills" width="700">

The window lists the skill groups of both toolkits in one scrolling list, with a heading for each toolkit and the
skills in each group. It also shows the latest release of each toolkit and whether your installed version is up to
date.

Enable only the skill groups relevant to your work. Agents trigger the right skills more reliably when fewer
skills are loaded. For details about each skill group, see the skills catalogs for the
[MATLAB Agentic Toolkit](https://github.com/matlab/matlab-agentic-toolkit/tree/main/skills-catalog) and the
[Simulink Agentic Toolkit](https://github.com/matlab/simulink-agentic-toolkit/tree/main/skills-catalog).

### Choose Skill Groups for One Project (Optional)

To enable additional skill groups for one project only, navigate to the project folder and run these
commands:

```matlab
cd <project folder>
registerMatlabSkills(Scope="project")
```

This enables the additional skill groups at **project scope**, on top of your user-scope skill groups. The
skills are copied into the project's skills folders (see [Where Skills Go](#where-skills-go)). If the project
uses Git, consider adding those folders to `.gitignore`: they are replaced on every run.

As the Agentic Toolkit Installer does, the project's skills folders get the core groups (`matlab-core`,
`model-based-design-core`) plus the project's own extra groups, even though the core groups are also set up
for all projects. Cursor's project folder gets the same set.

### Restart MATLAB and Check the Setup

After `setupMatlabAgents` finishes, restart MATLAB. The installer adds toolboxes to MATLAB, and they are on
the path only after a restart. Until then, `shareMATLABSession` and `satk_doctor` might not be found.

After MATLAB restarts, run this command:

```matlab
satk_doctor
```

`satk_doctor` checks the toolkit's MATLAB tools, the MATLAB path, and MATLAB session sharing. It is part of
the Simulink Agentic Toolkit, so it is available only when Simulink is installed. Fix any problems it reports,
then [verify the setup](#verify).

## Where Skills Go

Skills are copied into each agent's own skills folder. Links are not used, and nothing is put in the shared
`~/.agents/skills` folder. Copies work on every computer, including offline (air-gapped) computers, need no
symbolic-link permissions, and each agent loads each skill only once.

| Agent | All projects | One project | Set up by | Marker file in each skill |
|---|---|---|---|---|
| Claude Code | `~/.claude/skills` | `<project>/.claude/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| Codex | `~/.codex/skills` | `<project>/.codex/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| GitHub Copilot | `~/.copilot/skills` | `<project>/.github/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| Cursor | `~/.cursor/skills` | `<project>/.cursor/skills` | This repository, until the installer supports Cursor | `.mathworks-managed` |

The Cursor copies are made exactly as the Agentic Toolkit Installer makes its own: the same folders and the same
empty `.mathworks-managed` marker file. When the installer supports Cursor, its `configure` replaces these copies
itself, and `registerMatlabSkills` stops copying skills for Cursor. You do not need to clean anything up.

Every time `setupMatlabAgents` or `registerMatlabSkills` runs, the skill folders that carry the marker file are
deleted and copied again from the installed toolkits, with your current skill groups. That is how toolkit
updates, new skills, and groups you turn off take effect, the same way the Agentic Toolkit Installer does it. So:

- Do not edit these copies: your changes are lost on the next run.
- Skill folders without a marker file, such as your own skills, are never changed.

Older versions of these scripts linked the skills into `~/.agents/skills` and `~/.claude/skills`.
`setupMatlabAgents` and `registerMatlabSkills` remove those links, and nothing else, before they set up the
copies. They also replace Cursor copies marked `.matlab-customInstaller-managed` by an earlier version.

### Codex and GitHub Copilot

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

### Tool Timeout

Many MATLAB operations, such as simulations and test suites, take longer than the default tool timeout of some
agents. If your agent has a tool timeout setting for MCP servers, increase it, for example to 600 seconds.

## Where the Toolkits Are Installed

The Agentic Toolkit Installer keeps the toolkits, the MATLAB MCP Server, and its records in one storage folder.
`setupMatlabAgents` prints it in step 4. You can also run the installer's `status` command and read the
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
| `toolkits/matlab-agentic-toolkit/tools-catalog/matlab-core/tools.json` | The MATLAB desktop tools that the MCP server loads |
| `toolkits/simulink-agentic-toolkit/tools/tools.json` | The Simulink tools that the MCP server loads |
| `toolkits/<toolkit>/skills-catalog/<group>/<skill>/` | The skills. Each skill folder contains a `SKILL.md` file |
| `toolkits/<toolkit>/manifest.yaml` | The toolkit's skill groups. Groups marked `required: true` are always set up |
| `state.yaml` | What the installer installed and configured. The installer writes this file; do not edit it |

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

## Verify

Before you verify, [restart MATLAB and run `satk_doctor`](#restart-matlab-and-check-the-setup).
Then restart your agent and ask it to list the MATLAB MCP tools. Expected result:

- The agent lists the `matlab` MCP server with its tools:
  - The MATLAB tools, such as `evaluate_matlab_code` and `run_matlab_test_file`.
  - When Simulink is installed, the Simulink tools, such as `model_overview` and `model_read`.
  - On MATLAB R2025a or later, the MATLAB desktop tools `read_matlab_desktop` and `control_matlab_desktop`.
    These tools need R2025a; on earlier releases they are not available.

  Which tools appear depends on your MATLAB release and on the toolkit versions, so this guide does not give a
  number. The tests below check that the tools work.
- The agent's skills list includes the MATLAB and Simulink skills of the groups you chose.

Then run the two tests below in order. The MATLAB test checks the base connection first, so if the Simulink
test fails, you know the issue is specific to the Simulink setup. Ask your agent:

- To test MATLAB:
  ```
  Create a variable named k with a value of 5 in the MATLAB workspace, then plot a sine wave whose amplitude is the value of k.
  ```
- To test Simulink:
  ```
  Open the Simulink example sldemo_househeat in MATLAB using openExample("simulink_general/sldemo_househeatExample"), then describe the structure of the model.
  ```

Expected result:

- If no MATLAB session is shared, the agent opens a new MATLAB session.
- The MATLAB workspace contains a variable `k` with the value `5`, and a figure shows a sine wave with an
  amplitude of 5.
- The Simulink model opens in the same MATLAB session, and the agent describes it using the MCP tools, not by
  reading the `.slx` file directly.

## Update the Toolkits

MathWorks updates the toolkits regularly, typically every two weeks, so update often to get the latest
capabilities and fixes.

To get the latest versions of the toolkits, including the MATLAB MCP Server, run `setupMatlabAgents()` again.
It downloads the latest installer, updates the toolkits, copies the updated skills for every agent, and offers
to run `registerMatlabSkills` so that you can enable skill groups added in the new release.

Toolkit releases can rename skills. For example, SATK-2026.12.a renamed 32 Simulink skills, such as
`building-simulink-models` to `simulink-build-model`. The copied skills are replaced with the new names
automatically. If your own prompts, agent instruction files (such as `AGENTS.md` or `CLAUDE.md`), or scripts
use the old names, update them. For the full list, see the
[SATK-2026.12.a release notes](https://github.com/matlab/simulink-agentic-toolkit/releases/tag/SATK-2026.12.a).

### Update These Scripts

To update these scripts, download and extract the
[latest release](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/latest), which
lists what changed. Its folder name includes the new version, so swap the folders on the MATLAB path:

```matlab
rmpath("<old extracted folder>")
addpath("<new extracted folder>")
savepath
```

## Upgrade from a Previous Installation

If you set up the toolkits before the Agentic Toolkit Installer, with `setupAgenticToolkit`
(`agenticToolkitInstaller.mltbx`) or the earlier agent-driven setup, that installation must be removed before the
installer installs.

`setupMatlabAgents` looks for a previous installation in step 1 and lists what it finds. When you confirm the
install, it removes it from MATLAB, the same way as the
[manual installation guide](https://github.com/sameer-kariappa/matlab_agenticToolkits_manualInstall):

- Runs `setupAgenticToolkit("uninstall")`, if the earlier installer is present.
- Uninstalls the **MathWorks Agentic Toolkit Setup** and **MATLAB MCP Core Server Toolbox** add-ons.
- Deletes the earlier installer's folder, `~/.matlab/agentic-toolkits` (`%USERPROFILE%\.matlab\agentic-toolkits`
  on Windows).
- Deletes the old MCP server, `~/.local/bin/matlab-mcp-core-server`.
- Removes the MCP server entries that start the old server from your agents' configuration files: Claude Code,
  Cursor, Codex, GitHub Copilot, Visual Studio Code, and Gemini. Other entries are kept, and a backup of each
  changed file is saved next to it.

It also offers to comment out the old `addpath(...)` and `satk_initialize` lines in `startup.m`. If you copied
MATLAB or Simulink skills into an agent's skills folder by hand, delete them yourself.

### If the Installer Still Finds a Previous Installation

The installer removes what is left only when you run it yourself and confirm. If step 4 stops for this reason,
`setupMatlabAgents` prints the command to run with your paths filled in, which is easiest to copy. To finish:

1. Close your coding agents.
2. Run the installer that `setupMatlabAgents` downloaded. Replace `<matlabroot>` with the output of `matlabroot`
   in MATLAB.

   On macOS or Linux, in Terminal:
   ```bash
   ~/.matlab-agentic-setup/agentic-toolkit-installer install --skip-configure --matlab-root="<matlabroot>"
   ```
   For example, `--matlab-root="/Applications/MATLAB_R2026b.app"`.

   On Windows, in PowerShell:
   ```powershell
   & "$env:USERPROFILE\.matlab-agentic-setup\agentic-toolkit-installer.exe" install --skip-configure --matlab-root="<matlabroot>"
   ```
   For example, `--matlab-root="C:\Program Files\MATLAB\R2026b"`. Keep the quotes: the path contains a space.
3. When the installer asks to remove the previous installation, confirm.
4. In MATLAB, finish the setup:
   ```matlab
   setupMatlabAgents(SkipInstall=true)   % or setupMatlabAgents("Cursor", SkipInstall=true) for Cursor only
   ```

For details, see
[Migrate from a Previous Installation](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md).

## Options

### `setupMatlabAgents`

```matlab
setupMatlabAgents(Name=Value)             % all agents
setupMatlabAgents("Cursor", Name=Value)   % Cursor only
```

Older calls, such as `setupMatlabAgents("Claude")` or `setupMatlabAgents(["Cursor", "Claude"])`, still work and
set up all agents.

| Option | Default | Description |
|--------|---------|-------------|
| `MatlabRoot` | Current MATLAB (`matlabroot`) | MATLAB installation to configure for agents. Must be R2023a or later. Passed to the installer as `--matlab-root`. |
| `DisableTelemetry` | `false` | To disable anonymized data collection, set this option to `true`. Passed to the installer as `--disable-telemetry`. For details, see [Data Collection](#data-collection). |
| `InstallerPath` | Latest release | Use an installer you already downloaded instead of downloading the latest release. |
| `SkipInstall` | `false` | To skip the install and only recheck the agents, skill groups, and tests, set this option to `true`. |
| `ReplaceSkillCopies` | `true` | When a folder in `~/.cursor/skills` has the same name as a MATLAB skill but no marker file, move it to `~/.cursor/skills-backup/` and copy the skill. When `false`, the folder is left alone and that skill is not copied. |
| `FixStartup` | `true` | Offer to comment out old Simulink Agentic Toolkit setup lines in `startup.m`. A backup is saved first. |
| `AskRegisterSkills` | `true` | At the end of setup, offer to run `registerMatlabSkills`. |

For example:

```matlab
setupMatlabAgents(DisableTelemetry=true)
```

### `registerMatlabSkills`

```matlab
registerMatlabSkills(Name=Value)
```

| Option | Default | Description |
|--------|---------|-------------|
| `Scope` | `"user"` | Scope for the skill groups: `"user"` (available in all projects) or `"project"` (specific project folder only). |
| `ProjectFolder` | Current folder | Target folder for `"project"` scope. Ignored when `Scope` is `"user"`. |
| `Choose` | `true` when the MATLAB desktop is running | To use your saved choices without opening the selection window, set this option to `false`. |
| `Source` | `"github"` | Where to read the latest skill groups: `"github"` (latest releases) or `"local"` (installed toolkits only, no internet). |
| `ReplaceSkillCopies` | `true` | As for `setupMatlabAgents`. |
| `ShowBanner` | `true` | Show the title banner in the Command Window. |

### Files

| File | Description |
|------|-------------|
| `setupMatlabAgents.m` | Install or update the toolkits and set up all your agents. |
| `registerMatlabSkills.m` | Set up skill groups for all agents, at user or project scope. |
| `chooseMatlabSkills.m` | Skill group selection window and saved choices, used by `registerMatlabSkills`. |

## Uninstall

1. To remove the toolkits, MATLAB toolboxes, installer data, and the installer's agent configurations (Claude
   Code, Codex, GitHub Copilot), run the Agentic Toolkit Installer
   [`uninstall`](https://github.com/matlab/agentic-toolkit-installer#uninstall) command:
   ```bash
   # Linux/macOS
   ~/.matlab-agentic-setup/agentic-toolkit-installer uninstall

   # Windows
   %USERPROFILE%\.matlab-agentic-setup\agentic-toolkit-installer.exe uninstall
   ```
2. Check the MATLAB add-ons. The `uninstall` command removes MATLAB toolboxes only from the MATLAB
   installations it detects. If its output shows that some were left in place, uninstall the **Simulink Agentic
   Toolkit** and **MATLAB MCP Server Toolbox** add-ons with the Add-On Manager in MATLAB.
3. Cursor: delete the `matlab` entry from `~/.cursor/mcp.json`.
4. Cursor: delete the skill folders that contain a `.mathworks-managed` file (or, from older versions, a
   `.matlab-customInstaller-managed` file) from `~/.cursor/skills`, and from the `.cursor/skills` folder of any
   project.
5. If you used an older version of these scripts and did not run the new version: delete the MATLAB and
   Simulink skill links from `~/.agents/skills` and `~/.claude/skills`. Deleting a link does not change the
   toolkits.
6. In MATLAB, run `rmpref("MatlabAgenticToolkits")`.
7. Delete `~/.matlab-agentic-setup/`, `~/.agents/chosenMatlabSkills.md`, and the extracted folder. Then
   remove the folder from the MATLAB path and run `savepath`.

## Troubleshooting

| Problem | Solution |
|---|---|
| `shareMATLABSession`, `satk_doctor`, or the MCP tools fail with "Undefined function" | Restart MATLAB after setup, so that the toolboxes the installer added are on the path. If the problem continues, the installer did not find MATLAB: see the next row. |
| Setup warns that the installer output does not show `Installing toolkits for R20xx`, or the output shows `Unable to find MATLAB` | The installer did not find MATLAB, so it installed no MATLAB toolboxes. Run `setupMatlabAgents(MatlabRoot="<matlabroot>")` with your MATLAB installation folder, not its `bin` folder. |
| A tool call fails with `no valid MATLAB environments found` | No MATLAB session is shared, and the MCP server cannot find MATLAB to start one. This is common on macOS. Run `shareMATLABSession()` in MATLAB first. The Cursor entry that setup adds includes `--matlab-root`; for other agents, add `--matlab-root=<matlabroot>` to the `matlab` server arguments (the next `setupMatlabAgents` run replaces that entry), then restart the agent. |
| The agent does not see the MATLAB tools | Restart your agent after setup. In Cursor, check that the `matlab` MCP server is enabled in Cursor Settings. In Claude Code, run `claude mcp list`. |
| Setup stops in step 4 because of a previous installation | Run the installer once yourself in a terminal, then run `setupMatlabAgents` again with `SkipInstall=true`. See [Upgrade from a Previous Installation](#upgrade-from-a-previous-installation). |
| Skills from an update are missing | Run `registerMatlabSkills` again, and run `registerMatlabSkills(Scope="project")` in projects with project-scope skill groups. |
| An agent has no MATLAB skills or MCP server | Only installed agents are set up. If you installed the agent after setup, run `registerMatlabSkills(Choose=false)` or `setupMatlabAgents()` again. If it is installed, check that its command (`claude`, `codex`, `copilot`, or `cursor`) runs in a terminal. |
| macOS blocks the MATLAB MCP Server | Gatekeeper quarantine. Setup clears it; if it comes back, run `xattr -d com.apple.quarantine "<storage folder>/bin/matlab-mcp-server"`. See [Where the Toolkits Are Installed](#where-the-toolkits-are-installed). |
| Tool calls time out | Increase the MCP tool timeout in your agent's settings. See [Tool Timeout](#tool-timeout). |
| The agent lists the `matlab` server twice | The server is registered at more than one scope, or an entry from a previous installation remains. Keep one `matlab` entry. |
| The agent lists the skills twice | The agent also reads another agent's skills folder. See [Known Issues and Limitations](#known-issues-and-limitations). |
| Skills are set up but do not trigger reliably | Too many or overlapping skill groups are set up. Run `registerMatlabSkills` and choose fewer groups, or invoke the skill by name. |
| `satk_initialize` prints a deprecation warning, or `satk_doctor` warns about legacy `setupAgenticToolkit` files | Leftovers from an earlier setup. Remove `satk_initialize` from `startup.m` and your scripts. For the files, see [Migrate from a Previous Installation](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md). |
| The installer says a skill folder "already exists and is not managed by MathWorks" | A folder with the same name as a MATLAB skill is in that agent's skills folder, for example a link from an older version of these scripts. Run `setupMatlabAgents()`, which removes those links, or move the folder. |

## Known Issues and Limitations

- When the skills are also set up for Claude Code or Codex, skills might appear twice in Cursor, because
  Cursor can also load `~/.claude/skills` and `~/.codex/skills`. To avoid this, turn off **Cursor Settings >
  Chat > Third-Party Imports > Include Third-Party Plugins, Skills, and Other Configs**. For details, see
  [Cursor skill directories](https://cursor.com/docs/skills#skill-directories).
- The `matlab` MCP server entry that setup adds for Cursor loads the Simulink tools but not yet the MATLAB
  desktop tools (`read_matlab_desktop`, `control_matlab_desktop`) that MATK-2026.12.a added. The installer's
  entries for Claude Code, Codex, and GitHub Copilot load both.
- The installer's `configure` sets up every supported agent it finds (Claude Code, Codex, GitHub Copilot). It
  cannot be limited to one of them.
- Checking for the latest releases uses the GitHub API, which allows 60 unauthenticated requests per hour.
  Each check uses 4 requests. If a check fails, `registerMatlabSkills` uses the installed toolkits instead.
- MCP servers are registered at user scope only, as in the Agentic Toolkit Installer.
- The Agentic Toolkit Installer cannot remove a previous installation when it runs non-interactively.
  `setupMatlabAgents` removes it from MATLAB first; if the installer still finds something, you run the
  installer once in a terminal. See
  [Upgrade from a Previous Installation](#upgrade-from-a-previous-installation) and
  [matlab/agentic-toolkit-installer#12](https://github.com/matlab/agentic-toolkit-installer/issues/12).

## Data Collection

The Agentic Toolkit Installer and the MATLAB MCP Server may collect fully anonymized usage information and
send it to MathWorks. This data collection is on by default. To opt out, run
`setupMatlabAgents(DisableTelemetry=true)`. For details, see
[Data Collection](https://github.com/matlab/agentic-toolkit-installer#data-collection) in the Agentic Toolkit
Installer documentation.

## Security Considerations

When you use the toolkits and the MATLAB MCP Server, review and validate tool calls before you run them, and
keep a human in the loop for important actions. For more information, see
[User Interaction Model (MCP)](https://modelcontextprotocol.io/specification/latest/server/tools#user-interaction-model)
and [Security Considerations (MCP)](https://modelcontextprotocol.io/specification/latest/server/tools#security-considerations).

## Licensing and Usage

The code in this repository is available under the [MIT License](LICENSE).

The toolkits, the MATLAB MCP Server, and the Agentic Toolkit Installer are MathWorks software, covered by
their own licenses. MCP servers are only permitted to be used with MATLAB in accordance with the MathWorks
Software License Agreement, and must not be shared by multiple users.

## Contact Support

To report an issue or request an enhancement for this repository,
[create a GitHub issue](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/issues). For issues
with the toolkits themselves, see [Contact Support](https://github.com/matlab/agentic-toolkit-installer#contact-support)
in the Agentic Toolkit Installer documentation.

## Disclaimer

This is an independent project. It is not affiliated with or endorsed by The MathWorks, Inc. MATLAB and
Simulink are registered trademarks of The MathWorks, Inc.
