# MATLAB and Simulink Agentic Toolkits for Cursor and Claude

![Install, choose skills, share MATLAB, then connect your agent](docs/workflow.svg)

Run MATLAB&reg; and Simulink&reg; with these AI coding agents:

1. [Cursor](https://cursor.com)
2. [Claude Code](https://claude.com/product/claude-code), including the Code tab in the Claude desktop app

This repository uses the MathWorks [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer)
to set up these toolkits for your agent, from MATLAB:

- [MATLAB Agentic Toolkit (GitHub)](https://github.com/matlab/matlab-agentic-toolkit) — provides agent skills for MATLAB
- [Simulink Agentic Toolkit (GitHub)](https://github.com/matlab/simulink-agentic-toolkit) — provides agent skills for Simulink
- [MATLAB MCP Server (GitHub)](https://github.com/matlab/matlab-mcp-server) — connects agents to MATLAB and Simulink

> [!NOTE]
> The preferred way to install and configure the toolkits is MathWorks' own installer and configurator,
> [github.com/matlab/agentic-toolkit-installer](https://github.com/matlab/agentic-toolkit-installer).
> This repository is specifically for platforms like Cursor and the Claude desktop app's Code tab, to make
> setup and use easier there.

## Table of Contents

- [Requirements](#requirements)
- [Get Started](#get-started)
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

To install the toolkits and configure your agents, run this command in MATLAB:

```matlab
setupMatlabAgents("Cursor")              % or "Claude", or ["Cursor", "Claude"]
```

`setupMatlabAgents`:

1. Shows the installed and latest versions of the toolkits, looks for a previous installation, and asks you to
   confirm the install or update.
2. Downloads the Agentic Toolkit Installer and installs the MATLAB Agentic Toolkit, the Simulink Agentic
   Toolkit, and the MATLAB MCP Server.
3. Registers the MATLAB MCP Server with each agent you choose:
   - Cursor: in `~/.cursor/mcp.json`
   - Claude: at user scope in Claude Code
4. Enables the required skill groups (MATLAB Core, and Model-Based Design Core when Simulink is installed) at
   user scope.
5. Runs checks, prints a summary, and offers to run `registerMatlabSkills`.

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
all projects, then click **Register these skills**. To change your choices later, run `registerMatlabSkills`
again.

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

This enables the additional skill groups at **project scope**, on top of your user-scope skill groups.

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

To get the latest versions of the toolkits, including the MATLAB MCP Server, run `setupMatlabAgents` again.
It downloads the latest installer, updates the toolkits, and offers to run `registerMatlabSkills` so that you
can enable skill groups added in the new release.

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
4. In MATLAB, finish the setup for the same agents:
   ```matlab
   setupMatlabAgents("Cursor", SkipInstall=true)   % or "Claude", or ["Cursor", "Claude"]
   ```

The installer does not remove `startup.m` lines or project-level settings from the previous installation.
`setupMatlabAgents` offers to comment out the `startup.m` lines. For the rest, see
[Migrate from a Previous Installation](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md).

## Options

### `setupMatlabAgents`

```matlab
setupMatlabAgents(agents, Name=Value)
```

| Option | Default | Description |
|--------|---------|-------------|
| `MatlabRoot` | Current MATLAB (`matlabroot`) | MATLAB installation to configure for agents. Passed to the installer as `--matlab-root`. |
| `DisableTelemetry` | `false` | To disable anonymized data collection, set this option to `true`. Passed to the installer as `--disable-telemetry`. For details, see [Data Collection](#data-collection). |
| `InstallerPath` | Latest release | Use an installer you already downloaded instead of downloading the latest release. |
| `SkipInstall` | `false` | To skip the install and only recheck the agents, skill groups, and tests, set this option to `true`. |
| `ReplaceSkillCopies` | `true` | Replace copies of the required skills, made by other tools, with links. The copies are moved to a backup folder. |
| `FixStartup` | `true` | Offer to comment out old Simulink Agentic Toolkit setup lines in `startup.m`. A backup is saved first. |
| `AskRegisterSkills` | `true` | At the end of setup, offer to run `registerMatlabSkills`. |

For example:

```matlab
setupMatlabAgents(["Cursor", "Claude"], DisableTelemetry=true)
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
| `ShowBanner` | `true` | Show the title banner in the Command Window. |

### Files

| File | Description |
|------|-------------|
| `setupMatlabAgents.m` | Install or update the toolkits and configure your agents. |
| `registerMatlabSkills.m` | Enable skill groups at user or project scope. |
| `chooseMatlabSkills.m` | Skill group selection window and saved choices, used by `registerMatlabSkills`. |

## Uninstall

1. To remove the toolkits, MATLAB toolboxes, and installer data, run the Agentic Toolkit Installer
   [`uninstall`](https://github.com/matlab/agentic-toolkit-installer#uninstall) command:
   ```bash
   # Linux/macOS
   ~/.matlab-agentic-setup/agentic-toolkit-installer uninstall

   # Windows
   %USERPROFILE%\.matlab-agentic-setup\agentic-toolkit-installer.exe uninstall
   ```
2. Cursor: delete the `matlab` entry from `~/.cursor/mcp.json`.
3. Claude: run `claude mcp remove --scope user matlab`.
4. Delete the MATLAB and Simulink skill links from `~/.agents/skills` and `~/.claude/skills`, and from the
   `.agents/skills` and `.claude/skills` folders of any project. Deleting a link does not change the toolkits.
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

## Known Issues and Limitations

- When both Cursor and Claude Code are installed, skills might appear twice in Cursor, because Cursor also
  reads `.claude/skills`. To avoid this, turn off **Cursor Settings > Chat > Third-Party Imports > Include
  Third-Party Plugins, Skills, and Other Configs**. For details, see
  [Cursor skill directories](https://cursor.com/docs/skills#skill-directories).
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
`setupMatlabAgents(agents, DisableTelemetry=true)`. For details, see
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
