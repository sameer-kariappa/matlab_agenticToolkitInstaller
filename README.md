# MATLAB, Simulink, and Polyspace Agentic Toolkits for Cursor, Claude Code, Codex, GitHub Copilot, OpenCode, Grok Build, and Devin

![Install, choose skills, share MATLAB, then connect your agent](docs/workflow.svg)

Run MATLAB&reg;, Simulink&reg;, and Polyspace&reg; with these AI coding agents:

1. [Cursor](https://cursor.com)
2. [Claude Code](https://claude.com/product/claude-code), including the Code tab in the Claude desktop app
3. [OpenAI Codex](https://openai.com/codex/)
4. [GitHub Copilot](https://github.com/features/copilot) (Copilot CLI and Copilot in Visual Studio Code)
5. [OpenCode](https://opencode.ai) (OpenCode v2: CLI and desktop app)
6. [Grok Build](https://github.com/xai-org/grok-build) (xAI's `grok` CLI)
7. [Devin](https://devin.ai) (Devin CLI and Devin Desktop)

This repository uses the MathWorks [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer)
to set up the toolkits you choose for your agents, from MATLAB:

- [MATLAB Agentic Toolkit (GitHub)](https://github.com/matlab/matlab-agentic-toolkit) — provides agent skills for MATLAB
- [Simulink Agentic Toolkit (GitHub)](https://github.com/matlab/simulink-agentic-toolkit) — provides agent skills for Simulink
- [Polyspace Agentic Toolkit (GitHub)](https://github.com/mathworks/polyspace-agentic-toolkit) — provides agent skills and an MCP server for Polyspace
- [MATLAB MCP Server (GitHub)](https://github.com/matlab/matlab-mcp-server) — connects agents to MATLAB and Simulink

> [!NOTE]
> The preferred way to install and configure the toolkits is MathWorks' own installer and configurator,
> [github.com/matlab/agentic-toolkit-installer](https://github.com/matlab/agentic-toolkit-installer).
> This repository runs that installer from MATLAB for Claude Code, Codex, GitHub Copilot, and OpenCode, and sets up
> Cursor, Grok Build, and Devin, which the installer does not support yet, the same way the installer sets up
> the others. When the installer supports them, the setup stays the same.
>
> For other agents, including Gemini CLI and Sourcegraph Amp, which the installer no longer configures, see the
> [manual installation guide](https://github.com/sameer-kariappa/matlab_agenticToolkits_manualInstall) or
> MathWorks' [Manual Coding Agent Setup](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Manual-Coding-Agent-Setup.md).

## Table of Contents

- [Requirements](#requirements)
- [Get Started](#get-started)
- [Verify](#verify)
- [Update](#update)
- [More Information](#more-information)
- [Data Collection](#data-collection)
- [Security Considerations](#security-considerations)
- [Licensing and Usage](#licensing-and-usage)
- [Contact Support](#contact-support)

## Requirements

- MATLAB R2023a or later to run these scripts, whichever toolkits you choose. Earlier releases are not supported.
- For the Simulink Agentic Toolkit: Simulink.
- For the Polyspace Agentic Toolkit: Polyspace as You Code, Bug Finder, Code Prover, or Polyspace Test, R2025a or
  later.
- One or more supported AI coding agents:
  - [Cursor](https://cursor.com)
  - [Claude Code](https://claude.com/product/claude-code), or the Code tab in the Claude desktop app
  - [OpenAI Codex](https://openai.com/codex/)
  - [GitHub Copilot](https://github.com/features/copilot) CLI, or Copilot in Visual Studio Code
  - [OpenCode](https://opencode.ai) v2: the CLI (`opencode`) or the desktop app. OpenCode v1 is not supported.
  - [Grok Build](https://github.com/xai-org/grok-build) CLI (`grok`)
  - [Devin](https://devin.ai) CLI 3000.3 or later (`devin`), or Devin Desktop
- Supported platforms:
  - Windows (x64)
  - Linux (x64)
  - macOS (Intel or Apple Silicon)

## Get Started

### Download

In MATLAB, run these lines. They download the latest release into the folder `agenticMATLAB` in your MATLAB folder,
usually `Documents/MATLAB`, and add it to the MATLAB path:

```matlab
folder = fullfile(userpath,"agenticMATLAB");
unzip("https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/latest/download/agenticMATLAB.zip",folder)
addpath(folder)
```

You can use another folder that you can write to: change the first line. Or download
[agenticMATLAB.zip](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/latest/download/agenticMATLAB.zip)
in a browser, extract it into a folder, and add that folder to the path with `addpath`.

Keep the folder: these scripts [update themselves](#update) in it. `addpath` lasts until you close MATLAB. To keep the
folder on the path, add the line `addpath(fullfile(userpath,"agenticMATLAB"))` to your
[`startup.m`](https://www.mathworks.com/help/matlab/ref/startup.html).

### Run Setup

Close your coding agents and any other MATLAB sessions. The installer adds toolboxes to MATLAB, and MATLAB
sessions that are running pick them up only after a restart.

Then call `agenticMATLAB_setup` in MATLAB.

#### Syntax

```matlab
agenticMATLAB_setup
agenticMATLAB_setup(toolkits)
agenticMATLAB_setup(toolkits,Name=Value)
info = agenticMATLAB_setup(___)
```

#### Description

`agenticMATLAB_setup` opens a window where you choose the toolkits, then sets them up in every supported coding
agent on this computer. If you are not sure which syntax to use, use this one.

<img src="docs/chooseToolkitsApp.png" alt="Window with a checkbox for the MATLAB, Simulink, and Polyspace Agentic Toolkits" width="500">

`agenticMATLAB_setup(toolkits)` sets up the toolkits you name, without the window. Specify `toolkits` as one of
these values, or as an array of them:

| Value | Toolkit |
|---|---|
| `"matk"` | MATLAB Agentic Toolkit |
| `"satk"` | Simulink Agentic Toolkit |
| `"patk"` or `"polyspace"` | Polyspace Agentic Toolkit |
| `"all"` | All three |

`agenticMATLAB_setup(toolkits,Name=Value)` also sets options, such as which agents to set up. See
[`agenticMATLAB_setup` options](docs/Reference.md#agenticmatlab_setup).

`info = agenticMATLAB_setup(___)` also returns what was set up.

#### Examples

| To set up | Run |
|---|---|
| Toolkits you choose in a window | `agenticMATLAB_setup` |
| MATLAB only | `agenticMATLAB_setup("matk")` |
| MATLAB and Simulink | `agenticMATLAB_setup(["matk","satk"])` |
| Polyspace only | `agenticMATLAB_setup("patk")` |
| MATLAB, Simulink, and Polyspace | `agenticMATLAB_setup("all")` |
| MATLAB in Cursor, Grok Build, and Devin only | `agenticMATLAB_setup("matk",Agents="Cursor")` |
| MATLAB in agents that are not on the system PATH | `agenticMATLAB_setup("matk",AgentFolders="C:\portal\bin")` |

#### Tips

- Your choice is remembered: the next time, the window opens with it selected. The first time, MATLAB is
  selected, Simulink is selected if it is installed, and Polyspace is not.
- Each agent gets only what your toolkits need. If you leave out a toolkit you set up earlier, it is removed from
  your agents.
- Each run is also saved in a [log file](docs/Reference.md#log-files-and-older-installers), next to the installer in
  `~/.matlab-agentic-setup`. The installer's own logs and older versions of the installer are kept there too. See
  [Which Log to Look At](docs/Troubleshooting.md#which-log-to-look-at).
- In a script or with `matlab -batch`, specify `toolkits`: there is no window, so leaving it out is an error.

### What Setup Does

`agenticMATLAB_setup` finds the coding agents installed on this computer and sets up each of them:

1. Checks the installed and latest toolkit versions, and removes a previous installation after you confirm.
2. Checks your MATLAB release, and Simulink and Polyspace.
3. Downloads the MathWorks Agentic Toolkit Installer, and installs the toolkits.
4. Adds the MCP servers that your toolkits need to Claude Code, Codex, GitHub Copilot, OpenCode, Cursor, Grok Build,
   and Devin, set up the same way for every agent: the MATLAB MCP Server for MATLAB and Simulink, and the Polyspace
   MCP Server for Polyspace.
5. Registers the required skills of your toolkits, and any you chose before, for every agent. At the end, setup explains what skills are and asks
   whether to choose the ones that fit your work now, for all your projects on this computer. If you choose **Later**,
   setup reminds you how to do it. See [Register Skills](docs/Register-MATLAB-and-Simulink-Skills.md).
6. Runs tests, then ends with one table of all seven agents (set up, failed, or not found) and a list of every warning
   from the run.

For each step in detail, see [How Setup Works](docs/Reference.md#how-setup-works).

### If Your Agents Are Not on the System PATH

If setup shows an agent you have as "Not found", this is the likely reason. Setup finds most agents by their command
(`claude`, `codex`, `copilot`, `cursor`, `grok`, or `devin`) in the folders the agents usually install into and on the
system PATH. Some companies manage their agents through a portal such as
DevAI and keep these commands off the PATH. In that case, give the folder that contains the command. To find it, run
`where claude` (Windows) or `which claude` (macOS and Linux) in the terminal where the agent works:

```matlab
agenticMATLAB_setup("matk",AgentFolders="C:\Users\<you>\DevAI\bin")
```

The folder in this example is not a fixed location: ask your IT team or administrator for yours. The folders are
saved, so `agenticMATLAB_registerSkills` and later runs use them too. A new value replaces them. To clear them, run
`agenticMATLAB_setup(toolkits,AgentFolders=[])`. Ask your IT team before you set up agents that a portal manages. See
[Troubleshooting](docs/Troubleshooting.md).

### If You Use Polyspace

Include `"patk"` in the toolkits, or select Polyspace in the window. Setup warns you if it does not find Polyspace
(R2025a or later) on this computer. See [Polyspace](docs/Agents-and-MCP.md#polyspace).

### Restart MATLAB and Check the Setup

After `agenticMATLAB_setup` finishes, restart MATLAB. The installer adds toolboxes to MATLAB, and they are on
the path only after a restart. Until then, `shareMATLABSession` and `satk_doctor` might not be found.

After MATLAB restarts, run this command:

```matlab
satk_doctor
```

`satk_doctor` checks the toolkit's MATLAB tools, the MATLAB path, and MATLAB session sharing. It is part of
the Simulink Agentic Toolkit, so use it when you set up `"satk"`. Fix any problems it reports.

### Connect to a MATLAB Session

By default, your agent creates a new MATLAB session when you call it. To connect your agent to the MATLAB
session you are using, run this command in that session:

```matlab
shareMATLABSession()
```

For more options, see [Connect to a MATLAB Session](docs/Agents-and-MCP.md#connect-to-a-matlab-session).

## Verify

Before you verify, [restart MATLAB and run `satk_doctor`](#restart-matlab-and-check-the-setup).
Then restart your agent and ask it to list its MCP tools. Expected result:

- With `"matk"` or `"satk"`, the agent lists the `matlab` MCP server with its tools:
  - The MATLAB tools, such as `evaluate_matlab_code` and `run_matlab_test_file`.
  - With `"satk"`, the Simulink tools, such as `model_overview` and `model_read`.
  - On MATLAB R2025a or later, the MATLAB desktop tools `read_matlab_desktop` and `control_matlab_desktop`.
    These tools need R2025a; on earlier releases they are not available.

  Which tools appear depends on your MATLAB release and on the toolkit versions, so this guide does not give a
  number. The tests below check that the tools work.
- With `"patk"`, the agent lists the `polyspace` MCP server.
- The agent's skills list includes the skills of the groups you chose.

If you set up MATLAB and Simulink, run the two tests below in order. The MATLAB test checks the base connection first, so if the Simulink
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

## Update

MathWorks updates the toolkits regularly, typically every two weeks. To update them, run `agenticMATLAB_setup`
again. The window opens with the toolkits you chose last time.

These scripts have updates too. When there is a newer version, `agenticMATLAB_setup` asks whether to update them
first. After the update, run `agenticMATLAB_setup` again. To update only the scripts, run:

```matlab
agenticMATLAB_selfUpdate
```

The update replaces the scripts in the folder they are in, so your MATLAB path stays the same. For details, to upgrade from an older installation, or to uninstall, see
[Update and Uninstall](docs/Update-and-Uninstall.md).

## More Information

| Topic | Contents |
|---|---|
| [Register Skills](docs/Register-MATLAB-and-Simulink-Skills.md) | Register skills with `agenticMATLAB_registerSkills`, choose skill groups for all projects or one project, and where skills go |
| [Agents and MCP Servers](docs/Agents-and-MCP.md) | Connect to a MATLAB session, Polyspace, Codex, GitHub Copilot and OpenCode settings, and tool timeouts |
| [Update and Uninstall](docs/Update-and-Uninstall.md) | Update the toolkits and these scripts, upgrade from a previous installation, and uninstall |
| [Reference](docs/Reference.md) | How setup works, where the toolkits are installed, options, and files |
| [Troubleshooting](docs/Troubleshooting.md) | Common problems, and known issues and limitations |
| [Add an Agent](docs/Add-an-Agent.md) | For contributors: how the code is organized, add support for another agent, and run the tests |

## Data Collection

By default, the MathWorks products that setup installs send information about their use to MathWorks. To opt out, run
`agenticMATLAB_setup(toolkits,DisableTelemetry=true)`. For what each product sends, see its documentation:

- MATLAB MCP Server: [Telemetry](https://github.com/matlab/matlab-mcp-server#telemetry)
- Agentic Toolkit Installer: [Data Collection](https://github.com/matlab/agentic-toolkit-installer#data-collection)
- Polyspace MCP Server: [Data Collection](https://github.com/mathworks/polyspace-agentic-toolkit#data-collection)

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

This is an independent project. It is not affiliated with or endorsed by The MathWorks, Inc. MATLAB,
Simulink, and Polyspace are registered trademarks of The MathWorks, Inc.
