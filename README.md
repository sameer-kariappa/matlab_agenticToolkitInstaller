# MATLAB and Simulink Agentic Toolkits for Cursor, Claude Code, Codex, GitHub Copilot, OpenCode, Grok Build, and Devin

![Install, choose skills, share MATLAB, then connect your agent](docs/workflow.svg)

Run MATLAB&reg; and Simulink&reg; with these AI coding agents:

1. [Cursor](https://cursor.com)
2. [Claude Code](https://claude.com/product/claude-code), including the Code tab in the Claude desktop app
3. [OpenAI Codex](https://openai.com/codex/)
4. [GitHub Copilot](https://github.com/features/copilot) (Copilot CLI and Copilot in Visual Studio Code)
5. [OpenCode](https://opencode.ai) (OpenCode v2: CLI and desktop app)
6. [Grok Build](https://github.com/xai-org/grok-build) (xAI's `grok` CLI)
7. [Devin](https://devin.ai) (Devin CLI and Devin Desktop)

This repository uses the MathWorks [Agentic Toolkit Installer](https://github.com/matlab/agentic-toolkit-installer)
to set up these toolkits for your agent, from MATLAB:

- [MATLAB Agentic Toolkit (GitHub)](https://github.com/matlab/matlab-agentic-toolkit) — provides agent skills for MATLAB
- [Simulink Agentic Toolkit (GitHub)](https://github.com/matlab/simulink-agentic-toolkit) — provides agent skills for Simulink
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

- MATLAB R2023a or later, for both MATLAB-only and Simulink setups. Earlier releases are not supported.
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

1. Download the [latest release](https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/latest).
   Under **Assets**, click **Source code (zip)**.
2. Extract the ZIP file into a new folder. Choose any name and location, for example `agenticToolkitInstaller`.
3. In MATLAB, open that folder as the current folder.

### Run Setup

Close your coding agents and any other MATLAB sessions. The installer adds toolboxes to MATLAB, and MATLAB
sessions that are running pick them up only after a restart.

Then run this command in MATLAB:

```matlab
setupMatlabAgents()
```

For setup options, such as installing into a different MATLAB, using an installer you already downloaded, or
looking for agents in other folders, see [`setupMatlabAgents` options](docs/Reference.md#setupmatlabagents).

### What Setup Does

`setupMatlabAgents` finds the coding agents installed on this computer and sets up each of them:

1. Checks the installed and latest toolkit versions, and removes a previous installation after you confirm.
2. Checks your MATLAB release and Simulink.
3. Downloads the MathWorks Agentic Toolkit Installer, and installs the MATLAB Agentic Toolkit, the Simulink
   Agentic Toolkit, and the MATLAB MCP Server.
4. Adds the MATLAB MCP Server to Claude Code, Codex, GitHub Copilot, OpenCode, Cursor, Grok Build, and Devin, set up the
   same way for every agent.
5. Registers the MATLAB and Simulink skills for every agent, then asks whether to register your user-level
   skills now: these apply to all projects you work on on this computer. See [Register MATLAB and Simulink Skills](docs/Register-MATLAB-and-Simulink-Skills.md).
6. Runs tests and prints a summary.

For each step in detail, see [How Setup Works](docs/Reference.md#how-setup-works).

### If Your Agents Are Not on the System PATH

Setup finds an agent by its command (`claude`, `codex`, `copilot`, `cursor`, `grok`, or `devin`) in the folders the
agents usually install into and on the system PATH. Some companies manage their agents through a portal and
keep these commands off the PATH. In that case, give the folder that contains the command:

```matlab
setupMatlabAgents(AgentFolders="C:\Users\<you>\<portal folder>\bin")
```

The folders are saved, so `registerMatlabSkills` and later runs use them too. To clear them, run
`setupMatlabAgents(AgentFolders=[])`. Ask your IT team before you set up agents that a portal manages. See
[Troubleshooting](docs/Troubleshooting.md).

### If You Also Use Polyspace

Setup covers MATLAB and Simulink. To also set up the
[Polyspace Agentic Toolkit](https://github.com/mathworks/polyspace-agentic-toolkit) in all your agents, run:

```matlab
setupMatlabAgents(IncludePolyspace=true)
```

Setup asks you to confirm, then warns you if it does not find Polyspace (R2025a or later) on this computer. See
[Polyspace](docs/Agents-and-MCP.md#polyspace).

### Restart MATLAB and Check the Setup

After `setupMatlabAgents` finishes, restart MATLAB. The installer adds toolboxes to MATLAB, and they are on
the path only after a restart. Until then, `shareMATLABSession` and `satk_doctor` might not be found.

After MATLAB restarts, run this command:

```matlab
satk_doctor
```

`satk_doctor` checks the toolkit's MATLAB tools, the MATLAB path, and MATLAB session sharing. It is part of
the Simulink Agentic Toolkit, so it is available only when Simulink is installed. Fix any problems it reports.

### Connect to a MATLAB Session

By default, your agent creates a new MATLAB session when you call it. To connect your agent to the MATLAB
session you are using, run this command in that session:

```matlab
shareMATLABSession()
```

For more options, see [Connect to a MATLAB Session](docs/Agents-and-MCP.md#connect-to-a-matlab-session).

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

## Update

MathWorks updates the toolkits regularly, typically every two weeks. To update them, run `setupMatlabAgents()`
again from the folder that contains these scripts.

Until MathWorks supports your agent directly, we recommend keeping these scripts in a permanent folder and
adding that folder to the MATLAB path, so that `setupMatlabAgents` and `registerMatlabSkills` work from any
current folder:

```matlab
addpath("<your folder>")
```

To update these scripts, to upgrade from an older installation, or to uninstall, see
[Update and Uninstall](docs/Update-and-Uninstall.md).

## More Information

| Topic | Contents |
|---|---|
| [Register MATLAB and Simulink Skills](docs/Register-MATLAB-and-Simulink-Skills.md) | Register skills with `registerMatlabSkills`, choose skill groups for all projects or one project, and where skills go |
| [Agents and the MATLAB MCP Server](docs/Agents-and-MCP.md) | Connect to a MATLAB session, Codex, GitHub Copilot and OpenCode settings, and tool timeouts |
| [Update and Uninstall](docs/Update-and-Uninstall.md) | Update the toolkits and these scripts, upgrade from a previous installation, and uninstall |
| [Reference](docs/Reference.md) | How setup works, where the toolkits are installed, options, and files |
| [Troubleshooting](docs/Troubleshooting.md) | Common problems, and known issues and limitations |
| [Add an Agent](docs/Add-an-Agent.md) | For contributors: how the code is organized, add support for another agent, and run the tests |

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
