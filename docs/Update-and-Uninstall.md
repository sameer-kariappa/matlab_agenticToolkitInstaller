# Update and Uninstall

[Back to the README](../README.md)

- [Update the Toolkits](#update-the-toolkits)
- [Update These Scripts](#update-these-scripts)
- [Upgrade from a Previous Installation](#upgrade-from-a-previous-installation)
- [Uninstall](#uninstall)

## Update the Toolkits

MathWorks updates the toolkits regularly, typically every two weeks, so update often to get the latest
capabilities and fixes.

To get the latest versions of the toolkits, including the MATLAB MCP Server, run `agenticMATLAB_setup` again and
keep the toolkits it has selected. It downloads the latest installer, updates the toolkits, copies the updated skills for every agent, and offers
to run `agenticMATLAB_registerSkills` so that you can enable skill groups added in the new release.

## Update These Scripts

When there is a newer version of these scripts, `agenticMATLAB_setup` asks whether to update them before it does
anything else. After the update it stops: run it again to use the new version. If you choose **Not now**, setup
continues with the version you have. To update without running setup:

```matlab
agenticMATLAB_selfUpdate                    % update, if there is a newer version
agenticMATLAB_selfUpdate(CheckOnly=true)    % only check
```

The update works in the folder the scripts are in, wherever that is, so your MATLAB path stays the same:

1. It downloads the new version to a temporary folder and checks that it is complete.
2. If you changed any of these scripts, it lists the changed files and asks before replacing them.
3. It copies your present version to `~/.matlab-agentic-setup/archive/scripts-<version>`.
4. It replaces the scripts, and deletes files that the new version no longer has. Your own files in the folder are
   left alone. If a file cannot be replaced, your present version is put back.

To go back to an older version, copy its files from the archive folder over the scripts. To stay on a version, use
`agenticMATLAB_setup(toolkits,CheckForUpdate=false)`, which does not look for a newer one.

You can also run the [Download](../README.md#download) code again in the same folder. Unlike `agenticMATLAB_selfUpdate`,
this replaces scripts you changed without asking, keeps no copy of your present version, and leaves files that the new
version no longer has.

Two kinds of copies are different:

- **A clone of the Git repository** is not updated this way. Use `git pull`. Clones are for
  [working on these scripts](Add-an-Agent.md); to use them, [download the release](../README.md#download).
- **A "Source code" download** from GitHub does not say which version it is, so an update is always offered. The first
  update turns it into a normal copy.

### Update from v0.4.2 or Earlier

These versions cannot update themselves. [Download the latest release](../README.md#download) once, into a **new**
folder. Then delete the old folder, and remove it from your MATLAB path, your saved path, and `startup.m` if you added it there. The
functions have [new names](Reference.md#old-function-names).

## Upgrade from a Previous Installation

If you set up the toolkits before the Agentic Toolkit Installer, with `setupAgenticToolkit`
(`agenticToolkitInstaller.mltbx`) or the earlier agent-driven setup, that installation must be removed before the
installer installs.

`agenticMATLAB_setup` looks for a previous installation in step 1 and lists what it finds. When you confirm the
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
- Removes skill links into the old installation from `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`,
  and `~/.copilot/skills`.
- Deletes the earlier agent-driven setup's folder, `~/.simulink-agentic-toolkit`.
- Moves skill folders that have the name of a MathWorks skill but no `.mathworks-managed` marker, such as
  skills you copied by hand, from those skills folders to `<agent folder>/skills-backup/<date and time>/`. The
  installer does not replace such folders. Nothing is deleted: check the backup folder and delete it when you
  no longer need it.

It also offers to comment out the old `addpath(...)` and `satk_initialize` lines in `startup.m`.

### If the Installer Still Finds a Previous Installation

The installer removes what is left only when you run it yourself and confirm. If step 4 stops for this reason,
`agenticMATLAB_setup` prints the command to run with your paths filled in, which is easiest to copy. To finish:

1. Close your coding agents.
2. Run the installer that `agenticMATLAB_setup` downloaded. Replace `<matlabroot>` with the output of `matlabroot`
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
   agenticMATLAB_setup(toolkits,SkipInstall=true)
   ```

For details, see
[Migrate from a Previous Installation](https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md).

## Uninstall

1. To remove the toolkits, MATLAB toolboxes, installer data, and the installer's agent configurations (Claude
   Code, Codex, GitHub Copilot, OpenCode), run the Agentic Toolkit Installer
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
4. Cursor: delete the skill folders that contain a `.mathworks-managed` file from `~/.cursor/skills`, and from
   the `.cursor/skills` folder of any project.
5. Grok Build: delete the `[mcp_servers.matlab]` table from `~/.grok/config.toml`, and the skill folders that
   contain a `.mathworks-managed` file from `~/.grok/skills` and the `.grok/skills` folder of any project.
6. Devin: delete the `matlab` entry from `~/.config/devin/mcp_config.json`, and the skill folders that contain a
   `.mathworks-managed` file from `~/.config/devin/skills` and the `.devin/skills` folder of any project. On
   Windows, these are in `%APPDATA%\devin`. If you added `read_config_from` to `~/.config/devin/config.json`,
   remove it to load your other agents' skills again.
   If you set up Polyspace, also delete the `polyspace` entry from the file in steps 3, 5, and 6.
7. In MATLAB, run `rmpref("MatlabAgenticToolkits")`.
8. Delete `~/.matlab-agentic-setup/` (the installer, older versions of the installer and these scripts, and the log files), `~/.agents/chosenMatlabSkills.md`, and your folder for these scripts. If
   you added that folder to the MATLAB path, remove it with `rmpath("<your folder>")`.
