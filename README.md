# Set Up MATLAB, Simulink, and Polyspace for AI Coding Agents

![Install, choose skills, share MATLAB, then connect your agent](docs/workflow.svg)

From MATLAB, this repository helps you set up the MathWorks tools you choose for your agents:

- [MATLAB Agentic Toolkit (GitHub)](https://github.com/matlab/matlab-agentic-toolkit) — provides agent skills for MATLAB
- [Simulink Agentic Toolkit (GitHub)](https://github.com/matlab/simulink-agentic-toolkit) — provides agent skills for Simulink
- [Polyspace Agentic Toolkit (GitHub)](https://github.com/mathworks/polyspace-agentic-toolkit) — provides agent skills and an MCP server for Polyspace
- [MATLAB MCP Server (GitHub)](https://github.com/matlab/matlab-mcp-server) — connects agents to MATLAB and Simulink

> [!NOTE]
> MathWorks already offers the [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer), which supports Claude Code, Codex, GitHub Copilot, and OpenCode. This repository runs that installer from MATLAB, then extends the setup to Cursor, Grok Build, and Devin.
>
> You can also add support for additional agents. See [Add an Agent](docs/Add-an-Agent.md).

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
- For the Polyspace Agentic Toolkit: Polyspace as You Code, Bug Finder, Code Prover, or Polyspace Test, R2025a or later.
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

These lines download the latest release of this repository, and add it to the MATLAB path:

##### MATLAB

```matlab
% Choose where to put the installer.
folderName = fullfile(pwd,"agenticMATLAB");

% Download the latest version of the installer and add it to MATLAB path
unzip("https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/latest/download/agenticMATLAB.zip",folderName)
addpath(folderName)
```

### Run Setup

Close your coding agents and any other MATLAB sessions. The installer adds toolboxes to MATLAB, and MATLAB sessions that are running pick them up only after a restart. Run one of these commands in MATLAB:

##### MATLAB

```matlab
agenticMATLAB_setup
agenticMATLAB_setup(["matk","satk"])
info = agenticMATLAB_setup("all")

% To set options, you can add Name=Value arguments.
agenticMATLAB_setup("all",DisableTelemetry=true)
agenticMATLAB_setup("all",AgentFolders="C:\Users\<you>\DevAI\bin")
```

#### Description

`agenticMATLAB_setup` opens a window where you choose the toolkits, then sets them up in every supported coding agent on this computer.

<img src="docs/chooseToolkitsApp.png" alt="Window with a checkbox for the MATLAB, Simulink, and Polyspace Agentic Toolkits" width="500">

`agenticMATLAB_setup(["matk","satk"])` sets up the toolkits you name, without the window. Use one or more of these values:

| Value | Toolkit |
| --- | --- |
| `"matk"` | MATLAB Agentic Toolkit |
| `"satk"` | Simulink Agentic Toolkit |
| `"patk"` or `"polyspace"` | Polyspace Agentic Toolkit. See [Polyspace](docs/Agents-and-MCP.md#polyspace). |
| `"all"` | All three |

`agenticMATLAB_setup("all",DisableTelemetry=true)` sets up all three toolkits and stops them from sending usage information to MathWorks. For other options, such as which agents to set up, see [`agenticMATLAB_setup` options](docs/Reference.md#agenticmatlab_setup).

`agenticMATLAB_setup("all",AgentFolders="C:\Users\<you>\DevAI\bin")` also looks for your agents in the folder you name. Use this if your company manages your agents through a portal such as DevAI. See [If Your Agents Are Not on the System PATH](docs/Troubleshooting.md#if-your-agents-are-not-on-the-system-path).

`info = agenticMATLAB_setup("all")` also returns what was set up.

#### Tips

- The details of each setup run are saved in a [log file](docs/Reference.md#log-files-and-older-installers), along with the MathWorks installer's logs. See [Which Log to Look At](docs/Troubleshooting.md#which-log-to-look-at).

### What Setup Does

`agenticMATLAB_setup` finds the coding agents installed on this computer and sets up each of them:

1. Checks the installed and latest toolkit versions, and removes a previous installation after you confirm.
2. Checks your MATLAB release, and Simulink and Polyspace.
3. Downloads the MathWorks Agentic Toolkit Installer, and installs the toolkits.
4. Adds the MCP servers that your toolkits need to all [supported or added agents](#requirements).
5. Registers the required skills of your toolkits, and any you chose before, for every agent. At the end, setup explains what skills are and asks whether to choose the ones that fit your work now, for all your projects on this computer. See [Register Skills](docs/Register-MATLAB-and-Simulink-Skills.md).
6. Runs tests, then ends with one table of all agents (set up, failed, or not found) and a list of every warning from the run.

For each step in detail, see [How Setup Works](docs/Reference.md#how-setup-works).

### Restart MATLAB

After `agenticMATLAB_setup` finishes, restart MATLAB. The toolboxes that setup adds are on the MATLAB path only after a restart. If you installed only the Polyspace Agentic Toolkit, you can then go straight to [Verify](#verify).

To choose skills later, run the [Download](#download) code again in the same folder, then run `agenticMATLAB_registerSkills`. See [Register Skills](docs/Register-MATLAB-and-Simulink-Skills.md).

### Connect to a MATLAB Session

If you installed the MATLAB or Simulink Agentic Toolkit, you can connect your agent to the MATLAB session you are using. If you don't, your agent creates a new session when you call it. To connect, run this command in your session:

##### MATLAB

```matlab
shareMATLABSession()
```

For more options, see [Connect to a MATLAB Session](docs/Agents-and-MCP.md#connect-to-a-matlab-session).

## Verify

Restart your agent, then ask it to list its MCP tools and skills. If you installed the MATLAB or Simulink Agentic Toolkit, you see the `matlab` MCP server and its tools. If you installed the Polyspace Agentic Toolkit, you see the `polyspace` MCP server. The skills list includes any skills you chose.

Then, run the tests below for the toolkits you installed. Ask your agent:

- To test MATLAB:

  ```text
  Create a variable named k with a value of 5 in the MATLAB workspace, then plot a sine wave whose amplitude is the value of k.
  ```
- To test Simulink:

  ```text
  Open the Simulink example sldemo_househeat in MATLAB using openExample("simulink_general/sldemo_househeatExample"), then describe the structure of the model.
  ```

Expected result:

- If no MATLAB session is shared, the agent opens a new MATLAB session.
- The MATLAB workspace contains a variable `k` with the value `5`, and a figure shows a sine wave with an amplitude of 5.
- The Simulink model opens in the same MATLAB session, and the agent describes it using the MCP tools, not by reading the `.slx` file directly.

## Update

MathWorks updates the toolkits regularly, typically every two weeks. To keep up with the latest features and fixes, it is good practice to update your toolkits often. The simplest way is to add this repository to your MATLAB path permanently, then run `agenticMATLAB_setup` every two weeks.

To add it permanently:

1. Restart MATLAB.
2. Go to the `agenticMATLAB` folder that you downloaded.
3. Run this code:

##### MATLAB

```matlab
% Location of the agenticMATLAB folder. pwd is the current folder.
folderName = pwd;

% Add it to the MATLAB path and save the path for future sessions
addpath(folderName)
savepath
```

Then, whenever you want to update, run `agenticMATLAB_setup`. The window opens with the toolkits you chose last time. Setup also offers to update these scripts when there is a newer version.

For other ways to update, to upgrade from an older installation, or to uninstall, see [Update and Uninstall](docs/Update-and-Uninstall.md).

## More Information

| Topic | Contents |
| --- | --- |
| [Register Skills](docs/Register-MATLAB-and-Simulink-Skills.md) | Register skills with `agenticMATLAB_registerSkills`, choose skill groups for all projects or one project, and where skills go |
| [Agents and MCP Servers](docs/Agents-and-MCP.md) | Connect to a MATLAB session, Polyspace, Codex, GitHub Copilot and OpenCode settings, and tool timeouts |
| [Update and Uninstall](docs/Update-and-Uninstall.md) | Update the toolkits and these scripts, upgrade from a previous installation, and uninstall |
| [Reference](docs/Reference.md) | How setup works, where the toolkits are installed, options, and files |
| [Troubleshooting](docs/Troubleshooting.md) | Common problems, and known issues and limitations |
| [Add an Agent](docs/Add-an-Agent.md) | For contributors: how the code is organized, add support for another agent, and run the tests |

## Data Collection

By default, the MathWorks products that setup installs send information about their use to MathWorks. To opt out, run `agenticMATLAB_setup(toolkits,DisableTelemetry=true)`. For what each product sends, see its documentation:

- MATLAB MCP Server: [Telemetry](https://github.com/matlab/matlab-mcp-server#telemetry)
- Agentic Toolkit Installer: [Data Collection](https://github.com/matlab/agentic-toolkit-installer#data-collection)
- Polyspace MCP Server: [Data Collection](https://github.com/mathworks/polyspace-agentic-toolkit#data-collection)

## Security Considerations

When you use the toolkits and the MATLAB MCP Server, review and validate tool calls before you run them, and keep a human in the loop for important actions. For more information, see [User Interaction Model (MCP)](https://modelcontextprotocol.io/specification/latest/server/tools#user-interaction-model) and [Security Considerations (MCP)](https://modelcontextprotocol.io/specification/latest/server/tools#security-considerations).

## Licensing and Usage

The code in this repository is available under the [MIT License](LICENSE).

The toolkits, the MATLAB MCP Server, and the Agentic Toolkit Installer are MathWorks software, covered by their own licenses. MCP servers are only permitted to be used with MATLAB in accordance with the MathWorks Software License Agreement, and must not be shared by multiple users.

## Contact Support

To report an issue or request an enhancement for this repository, [create a GitHub issue](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/issues). For issues with the toolkits themselves, see [Contact Support](https://github.com/matlab/agentic-toolkit-installer#contact-support) in the Agentic Toolkit Installer documentation.

## Disclaimer

This is an independent project. It is not affiliated with or endorsed by The MathWorks, Inc. MATLAB, Simulink, and Polyspace are registered trademarks of The MathWorks, Inc.
