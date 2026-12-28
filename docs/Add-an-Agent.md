# Add an Agent

[Back to README](../README.md)

These scripts set up three agents themselves, because the MathWorks Agentic Toolkit
Installer does not support them yet: Cursor, Grok Build, and Devin. Each is a class in
[`+agentSetup/+internal/+agent`](../+agentSetup/+internal/+agent). Adding
another agent means adding one class. The steps that set up
the MCP server, copy the skills, run the tests and print the summary loop over
the agents, so they need no change.

Work in a clone of the GitHub repository: the release download leaves out the
tests (`tests/`) and the CI workflow (`.github/`).

Add an agent here only if the installer does not support it. When the installer
supports an agent, its `configure` sets it up: remove the agent's class from
`list.m` instead.

## Steps

1. Copy [`GrokBuild.m`](../+agentSetup/+internal/+agent/GrokBuild.m) to a new file
   in the same folder, for example `Kiro.m`, and rename the class to match.

2. Fill in the constant properties:

   | Property | Example | Used for |
   |---|---|---|
   | `Name` | `"Kiro"` | Output, summary rows, and the agents named in the docs |
   | `Product` | `"Kiro CLI"` | What is looked for: "Kiro CLI not found" |
   | `Arg` | `"Kiro"` | `agenticMATLAB_setup(toolkits,Agents="Kiro")` |
   | `Aliases` | `strings(1, 0)` | Other accepted spellings of `Arg` (case is ignored anyway) |
   | `Key` | `"kiro"` | Field of the results: `info.kiro`, `result.kiro`, `result.kiroFolder` |
   | `Folder` | `".kiro"` | Its folder in the home folder and in projects |
   | `McpFileName` | `"config.json"` | Its MCP configuration file in `Folder` |

   The skills are copied into `<Folder>/skills` and the MCP configuration is
   `~/<Folder>/<McpFileName>`. If the agent keeps them elsewhere, override the
   `skillsFolder` and `mcpFile` methods, and `homeFolderText` (how the output
   shows its folder). [`Devin.m`](../+agentSetup/+internal/+agent/Devin.m) does
   this: `~/.config/devin` for all projects, `.devin` in a project.

3. Write the methods:

   - `locate`: where the agent is installed, or `""`. Look in the folder its
     installer uses, then on the PATH (`agentSetup.internal.util.findOnPath`).
   - `setServer`, `checkServer` and `removeServer`: add, test and remove an MCP
     server entry (`"matlab"` or `"polyspace"`, depending on the toolkits).
     For a JSON file with an `mcpServers` object (like Cursor), call
     `agentSetup.internal.json.setServer`, `checkServer` and `removeServer`. For a TOML file with
     `[mcp_servers.<name>]` tables (like Grok Build), call the `toml` ones. Other
     formats need a new writer that keeps the user's other entries and saves a
     backup first (`agentSetup.internal.util.backupFile`).
   - `printManualEntry` (optional): what to add by hand when `setServer` fails.
   - `remind` (optional): a note printed after the skills are set up, as Cursor's
     and Devin's notes about skills appearing more than once.

   Each method needs its own `import` line for the functions it calls (an
   `import` does not carry over to the next method). `tests/unit/ImportsTest`
   checks this.

4. Add the class to [`list.m`](../+agentSetup/+internal/+agent/list.m).

5. Run the tests:

   ```matlab
   addpath("tests")
   runAgentSetupTests
   ```

   `AgentTest` runs every test for every agent in `list.m`: the names do not clash,
   the argument selects it, and its MCP entry can be added, found again and
   updated. Add a test for how `locate` finds the agent, as
   `grokFoundInItsBinFolder` does.

   Some tests show as **incomplete**: they skipped themselves because they do not
   apply on this computer. That is expected, not a failure. After the counts, the
   runner lists each one with its reason, and on GitHub the job's summary page
   shows the same list. For example, on Windows 8 are incomplete: the integration
   tests (their fake installer is a shell script), the symbolic link tests
   (Windows needs admin rights or Developer Mode for links), and the macOS-only
   Cursor location. They all run on the macOS and Linux runners.

6. Update the user docs: the agent lists in the [README](../README.md), a section in
   [Agents and MCP Servers](Agents-and-MCP.md) (where its MCP entry and
   skills go, and anything it reads from other agents' folders), the options in
   [Reference](Reference.md), and [Update and Uninstall](Update-and-Uninstall.md).
   The help text of `agenticMATLAB_setup.m` and `agenticMATLAB_registerSkills.m` names the
   agents too.

## How the Code Is Organized

| Folder | Contents |
|---|---|
| `agenticMATLAB_setup.m` | The seven setup steps, each a local function |
| `agenticMATLAB_registerSkills.m` | Register the skills (the skill group window is `skills.choose` and `skills.chooseGroups`) |
| `agenticMATLAB_selfUpdate.m` | Update these scripts; it replaces the files itself, with helpers in `+selfupdate` |
| `+agentSetup/+internal` | Everything else, by namespace: `help agentSetup.internal` |
| `+agentSetup/+internal/+legacy` | Earlier installations; removable as a whole: `help agentSetup.internal.legacy` |
| `tests/unit` | Fast tests of the namespace functions, imports and Code Analyzer |
| `tests/integration` | `agenticMATLAB_setup` and `agenticMATLAB_registerSkills` against a fake installer (macOS and Linux) |
| `.github/workflows/tests.yml` | Runs all tests on Linux, Windows and macOS for every pull request |
| `.github/workflows/release.yml` | Makes a draft release when a version tag is pushed |
| `.github/scripts/build_release.py` | Builds the release files, `agenticMATLAB.zip` and `release.json` |

## Make a Release

1. Choose the version: the MathWorks installer's version (v0.5.0), with a fourth number for later releases for the
   same installer (v0.5.0.1).
2. Push the tag from `main`: `git tag v0.5.0.1`, then `git push origin v0.5.0.1`. The workflow runs the tests and makes
   a draft release.
3. On GitHub, write the notes and publish the draft as the latest release. From then on, `agenticMATLAB_setup` offers it.

Do not edit the release files or move the tag of a published release: copies that already have that version would not
see the change. Release the next number instead. The latest release must always have both files, or nobody is offered
an update.
