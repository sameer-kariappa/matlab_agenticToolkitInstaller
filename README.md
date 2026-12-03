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

## Table of Contents

- [Requirements](#requirements)
- [Get Started](#get-started)
- [Where Skills Go](#where-skills-go)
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

- MATLAB R2023a or later (for both MATLAB and Simulink).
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

You do not need to clone this repository. Download its contents as a ZIP file instead:

1. [Download the ZIP file](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/archive/refs/heads/main.zip),
   or on the repository page, click **Code > Download ZIP**.
2. Extract the ZIP file to a folder of your choice. This creates a folder named
   `matlab_agenticToolkitInstaller-main`.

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

`setupMatlabAgents`:

1. Shows the installed and latest versions of the toolkits, looks for a previous installation, and asks you to
   confirm the install or update.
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

If you used `setupAgenticToolkit` or the earlier agent-driven setup, see
[Upgrade from a Previous Installation](#upgrade-from-a-previous-installation).

### Choose Skill Groups

If you did not choose skill groups at the end of setup, run this command:

```matlab
registerMatlabSkills
```

In the window that opens, select the skill groups to enable at **user scope**, which makes them available in
all projects, then click **Register these skills**. `registerMatlabSkills` sets up the chosen groups, plus the
required groups, for every agent. To change your choices later, run `registerMatlabSkills` again.

<img src="docs/registerSkillsApp.png" alt="Skill group selection window opened by registerMatlabSkills" width="700">

The window lists the skill groups of each toolkit on its own tab, with the skills in each group. It also shows
the latest release of each toolkit and whether your installed version is up to date.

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
- For long MATLAB operations, such as test suites and simulations, add `tool_timeout_sec = 600` or higher.

For details, see
[Configuration and Troubleshooting](https://github.com/matlab/matlab-agentic-toolkit/blob/main/Configuration_and_Troubleshooting.md)
in the MATLAB Agentic Toolkit.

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
Then restart your agent and ask it:

- To test MATLAB:
  ```
  Create a variable named k with a value of 5 in the MATLAB workspace, then plot a sine wave whose amplitude is the value of k.
  ```
- To test Simulink:
  ```
  Open the Simulink example sldemo_househeat in MATLAB using openExample("simulink_general/sldemo_househeatExample"), then describe the structure of the model.
  ```

## Update the Toolkits

To get the latest versions of the toolkits, including the MATLAB MCP Server, run `setupMatlabAgents()` again.
It downloads the latest installer, updates the toolkits, copies the updated skills for every agent, and offers
to run `registerMatlabSkills` so that you can enable skill groups added in the new release.

## Upgrade from a Previous Installation

If you set up the toolkits before the Agentic Toolkit Installer, with `setupAgenticToolkit`
(`agenticToolkitInstaller.mltbx`) or the earlier agent-driven setup, the installer must remove that installation
before it installs. It removes it only when you run it yourself and confirm, not when `setupMatlabAgents` runs it
from MATLAB.

`setupMatlabAgents` looks for a previous installation in step 1 and lists what it finds. If the install then
stops, it prints the command to run with your paths filled in, which is easiest to copy. To finish:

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

The installer does not remove `startup.m` lines or project-level settings from the previous installation.
`setupMatlabAgents` offers to comment out the `startup.m` lines. For the rest, see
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
| `MatlabRoot` | Current MATLAB (`matlabroot`) | MATLAB installation to configure for agents. Passed to the installer as `--matlab-root`. |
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
2. Cursor: delete the `matlab` entry from `~/.cursor/mcp.json`.
3. Cursor: delete the skill folders that contain a `.mathworks-managed` file (or, from older versions, a
   `.matlab-customInstaller-managed` file) from `~/.cursor/skills`, and from the `.cursor/skills` folder of any
   project.
4. If you used an older version of these scripts and did not run the new version: delete the MATLAB and
   Simulink skill links from `~/.agents/skills` and `~/.claude/skills`. Deleting a link does not change the
   toolkits.
5. In MATLAB, run `rmpref("MatlabAgenticToolkits")`.
6. Delete `~/.matlab-agentic-setup/`, `~/.agents/chosenMatlabSkills.md`, and the extracted folder. Then
   remove the folder from the MATLAB path and run `savepath`.

## Troubleshooting

| Problem | Solution |
|---|---|
| `shareMATLABSession` is not found | Restart MATLAB after setup, so that the toolbox the installer added is on the path. |
| The agent does not see the MATLAB tools | Restart your agent after setup. In Cursor, check that the `matlab` MCP server is enabled in Cursor Settings. In Claude Code, run `claude mcp list`. |
| Setup stops in step 4 because of a previous installation | Run the installer once yourself in a terminal, then run `setupMatlabAgents` again with `SkipInstall=true`. See [Upgrade from a Previous Installation](#upgrade-from-a-previous-installation). |
| Skills from an update are missing | Run `registerMatlabSkills` again, and run `registerMatlabSkills(Scope="project")` in projects with project-scope skill groups. |
| An agent has no MATLAB skills or MCP server | Only installed agents are set up. If you installed the agent after setup, run `registerMatlabSkills(Choose=false)` or `setupMatlabAgents()` again. If it is installed, check that its command (`claude`, `codex`, `copilot`, or `cursor`) runs in a terminal. |
| The installer says a skill folder "already exists and is not managed by MathWorks" | A folder with the same name as a MATLAB skill is in that agent's skills folder, for example a link from an older version of these scripts. Run `setupMatlabAgents()`, which removes those links, or move the folder. |

## Known Issues and Limitations

- When the skills are also set up for Claude Code or Codex, skills might appear twice in Cursor, because
  Cursor can also load `~/.claude/skills` and `~/.codex/skills`. To avoid this, turn off **Cursor Settings >
  Chat > Third-Party Imports > Include Third-Party Plugins, Skills, and Other Configs**. For details, see
  [Cursor skill directories](https://cursor.com/docs/skills#skill-directories).
- The installer's `configure` sets up every supported agent it finds (Claude Code, Codex, GitHub Copilot). It
  cannot be limited to one of them.
- Checking for the latest releases uses the GitHub API, which allows 60 unauthenticated requests per hour.
  Each check uses 4 requests. If a check fails, `registerMatlabSkills` uses the installed toolkits instead.
- MCP servers are registered at user scope only, as in the Agentic Toolkit Installer.
- The Agentic Toolkit Installer cannot remove a previous installation when it runs non-interactively, so
  `setupMatlabAgents` cannot either. You run the installer once in a terminal instead. See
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
