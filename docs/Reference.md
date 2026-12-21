# Reference

[Back to the README](../README.md)

- [How Setup Works](#how-setup-works)
- [Where the Toolkits Are Installed](#where-the-toolkits-are-installed)
- [Options](#options)
- [Files](#files)

## How Setup Works

`setupMatlabAgents`:

1. Shows the installed and latest versions of the toolkits (the Polyspace toolkit too, with
   `IncludePolyspace=true`), looks for a previous installation, and asks you to confirm the install or update. When you confirm, it removes the previous installation first. For details,
   see [Upgrade from a Previous Installation](Update-and-Uninstall.md#upgrade-from-a-previous-installation).
2. Downloads the Agentic Toolkit Installer and installs the MATLAB Agentic Toolkit, the Simulink Agentic
   Toolkit, and the MATLAB MCP Server.
3. Adds the MATLAB MCP Server for Cursor in `~/.cursor/mcp.json`, when Cursor is installed, and for the Grok
   Build CLI in `~/.grok/config.toml` and for Devin in `~/.config/devin/mcp_config.json`, when they are
   installed. The entries are built from the installer's
   `state.yaml` the same way the installer builds the entries for the other agents. See
   [How the MCP Server Entries Are Set Up](Agents-and-MCP.md#how-the-mcp-server-entries-are-set-up).
4. Sets up the skills: the required skill group (Model-Based Design Core, when Simulink is installed) plus any
   groups you chose earlier. It runs the installer's `configure`, which sets up the skills
   and the MATLAB MCP Server for every Claude Code, Codex, GitHub Copilot, and OpenCode installation it finds, and copies
   the same skills for Cursor, Grok Build, and Devin when they are installed. For details, see
   [Register MATLAB and Simulink Skills](Register-MATLAB-and-Simulink-Skills.md#where-skills-go).
5. Runs checks, prints a summary, and asks whether to register your user-level skills now. If you agree, it runs
   `registerMatlabSkills(Scope="user")`.

Every agent is set up only if it is installed on this computer. The installer skips the agents it does not
find, and `setupMatlabAgents` does the same for Cursor, Grok Build, and Devin. If you install an agent later, run `setupMatlabAgents()`
or `registerMatlabSkills` again.

The MATLAB that runs `setupMatlabAgents`, or the one you give with the `MatlabRoot` option, is the MATLAB
that gets the toolboxes. To use the toolkits with several MATLAB releases, run `setupMatlabAgents` from each of
them. The agents are set up the same way each time: they connect to whichever MATLAB session you share with
`shareMATLABSession()`.

If the installer does not find MATLAB, it installs no MATLAB toolboxes. `setupMatlabAgents` warns you when the
installer output does not show `Installing toolkits for R20xx`.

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

## Options

### `setupMatlabAgents`

```matlab
setupMatlabAgents(Name=Value)                % all agents
setupMatlabAgents("Cursor", Name=Value)      % Cursor, Grok Build, and Devin only
setupMatlabAgents("GrokBuild", Name=Value)   % the same
setupMatlabAgents("Devin", Name=Value)       % the same
```

`"Cursor"`, `"GrokBuild"`, and `"Devin"` do the same thing: they skip the installer's agents (Claude Code,
Codex, GitHub Copilot, OpenCode) and set up Cursor, Grok Build, and Devin, each one that is installed on this computer.

Older calls, such as `setupMatlabAgents("Claude")` or `setupMatlabAgents(["Cursor", "Claude"])`, still work and
set up all agents.

| Option | Default | Description |
|--------|---------|-------------|
| `MatlabRoot` | Current MATLAB (`matlabroot`) | MATLAB installation that gets the toolboxes. Must be R2023a or later. Passed to the installer as `--matlab-root`. |
| `DisableTelemetry` | `false` | To disable anonymized data collection, set this option to `true`. Passed to the installer as `--disable-telemetry`. For details, see [Data Collection](../README.md#data-collection). |
| `InstallerPath` | Latest release | Use an installer you already downloaded instead of downloading the latest release. |
| `SkipInstall` | `false` | To skip the install and only recheck the agents, skill groups, and tests, set this option to `true`. |
| `ReplaceSkillCopies` | `true` | When a folder in `~/.cursor/skills` has the same name as a MATLAB skill but no marker file, move it to `~/.cursor/skills-backup/` and copy the skill. When `false`, the folder is left alone and that skill is not copied. |
| `FixStartup` | `true` | Offer to comment out old Simulink Agentic Toolkit setup lines in `startup.m`. A backup is saved first. |
| `AskRegisterSkills` | `true` | At the end of setup, ask whether to register user-level skills now. |
| `AgentFolders` | Saved folders, or none | Extra folders that contain the agents' commands (`claude`, `codex`, `copilot`, `cursor`, `grok`, `devin`), for agents that are not on the system PATH. They are searched first, and added to the front of the PATH that the MathWorks installer runs with. Saved for later runs and `registerMatlabSkills`. `[]` clears them. Without this option, setup searches only the usual install folders and the PATH. |
| `IncludePolyspace` | Saved choice, or `false` | To also set up the Polyspace Agentic Toolkit in all your agents, set this option to `true`. Asks you to confirm, and warns if Polyspace is not found. Saved for later runs and `registerMatlabSkills`. `false` removes it again. See [Polyspace](Agents-and-MCP.md#polyspace). |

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
| `Scope` | Ask | Scope for the skill groups: `"user"` (available in all projects) or `"project"` (specific project folder only). When not given, a window asks; without the MATLAB desktop, `"user"`. |
| `ProjectFolder` | Current folder | Target folder for `"project"` scope. Ignored when `Scope` is `"user"`. |
| `Choose` | `true` when the MATLAB desktop is running | To use your saved choices without opening the selection window, set this option to `false`. |
| `Source` | `"local"` | Where to read the skill groups: `"local"` (the installed toolkits; GitHub only if a toolkit's local files are missing) or `"github"` (the latest releases). |
| `ReplaceSkillCopies` | `true` | As for `setupMatlabAgents`. |
| `ShowBanner` | `true` | Show the title banner in the Command Window. |
| `AgentFolders` | Saved folders, or none | As for `setupMatlabAgents`. |
| `IncludePolyspace` | Saved choice, or `false` | As for `setupMatlabAgents`. With `true`, the window also lists the Polyspace skill groups. |

## Files

| File | Description |
|------|-------------|
| `setupMatlabAgents.m` | Install or update the toolkits and set up all your agents. |
| `registerMatlabSkills.m` | Set up skill groups for all agents, at user or project scope. |
| `+agentSetup/` | The code these two scripts use. Keep it in the same folder as the scripts. |
| `tests/` | Tests: `addpath("tests")`, then `runAgentSetupTests`. They change nothing outside temporary folders. In the GitHub repository only: the release download leaves out `tests/` and `.github/`. |

To add support for another agent, see [Add an Agent](Add-an-Agent.md).
