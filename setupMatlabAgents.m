function setupInfo = setupMatlabAgents(agents, opts)
%SETUPMATLABAGENTS  Install or update the MATLAB & Simulink Agentic Toolkits for all your coding agents.
%
%   setupMatlabAgents()                         % all agents (the default)
%   setupMatlabAgents("Cursor")                 % Cursor and Grok Build only
%   setupMatlabAgents("GrokBuild")              % the same: Cursor and Grok Build only
%   setupMatlabAgents(Name=Value, ...)
%   info = setupMatlabAgents(...)
%
%   By default every coding agent is set up, so you can use any of them:
%     Claude Code, Codex, GitHub Copilot  by the MathWorks Agentic Toolkit Installer
%                 ("configure"): every one of these it finds on this computer gets
%                 the skills (copied into ~/.claude/skills, ~/.codex/skills,
%                 ~/.copilot/skills, marked .mathworks-managed) and the MCP server.
%                 Agents you install later are set up when you run this again.
%     Cursor      not supported by the installer yet, so set up here, the same way:
%                 when Cursor is found on this computer, the skills are copied into
%                 ~/.cursor/skills (marked .mathworks-managed, like the installer's
%                 own copies) and the MCP server is added to ~/.cursor/mcp.json with
%                 the same arguments the installer uses. When the installer supports
%                 Cursor, its configure takes these over and setup stops copying.
%     Grok Build  xAI's "grok" CLI, not supported by the installer either: set up
%                 here like Cursor, when it is found (~/.grok/bin or the path). The
%                 skills are copied into ~/.grok/skills and the MCP server is added
%                 to ~/.grok/config.toml as [mcp_servers.matlab].
%   setupMatlabAgents("Cursor") and setupMatlabAgents("GrokBuild") do the same: they
%   skip the installer's agents and set up Cursor and Grok Build, each one that is
%   found on this computer.
%   Agents that are not found are skipped, by the installer and here alike. Install
%   them, then run this again.
%   Older calls such as setupMatlabAgents("Claude") or setupMatlabAgents(["Cursor",
%   "Claude"]) still work and set up all agents.
%
%   Run it the first time, and again whenever you want the latest toolkits. Updates
%   follow MathWorks' recommended path (agentic-toolkit-installer README, "Update the
%   Installer and Toolkits"): download the installer again and rerun "install
%   --skip-configure". The toolkits are replaced in place; nothing is uninstalled.
%
%     Step 1  Existing toolkits: show installed vs latest versions and what will be
%             replaced, then ask once: Install/Update or Cancel. Also looks for a
%             previous installation (setupAgenticToolkit or the earlier
%             agent-driven setup) and checks startup.m for lines from an old manual
%             SATK setup. After you confirm, removes the previous installation, as
%             the manual-install guide does: setupAgenticToolkit("uninstall"), the
%             old add-ons, ~/.matlab/agentic-toolkits, the old MCP server
%             (matlab-mcp-core-server) and the agents' MCP entries that start it
%             (a backup of each changed file is saved first), skill links into the
%             old folders, and ~/.simulink-agentic-toolkit. Skill folders in
%             ~/.agents, ~/.claude, ~/.codex and ~/.copilot that have a MathWorks
%             skill's name but no .mathworks-managed marker (which the installer
%             will not replace) are moved to <agent>/skills-backup/<time>/.
%     Step 2  System: MATLAB version, Simulink (version, licence), OS and version,
%             and which agents are installed.
%     Step 3  Download the latest Agentic Toolkit Installer for this OS.
%     Step 4  Install / update the toolkits:
%             "install --non-interactive --skip-configure", then a Before -> After table.
%             First removes the skill links that older versions of these scripts made
%             in ~/.agents/skills, ~/.claude/skills and ~/.cursor/skills.
%             If the installer still finds a previous installation, it will not
%             remove it non-interactively. If it stops for that reason, setup
%             explains why and gives the command to run once in a terminal.
%             Warns when the output shows the installer did not find MATLAB.
%     Step 5  Cursor's MCP server, when Cursor is found: the "matlab" entry in
%             ~/.cursor/mcp.json (other servers are kept; a backup is saved first).
%             It is built from the installer's state.yaml exactly as the installer's
%             "configure" builds the other agents' entries: the server, its extension
%             files (tools.json), any arguments saved there, and --disable-telemetry
%             when telemetry is off. Like those entries it has no --matlab-root: the
%             agent connects to the MATLAB session shared with shareMATLABSession().
%             MatlabRoot only decides which MATLAB gets the toolboxes.
%             Grok Build CLI (xAI's "grok"), when found: the same entry as a
%             [mcp_servers.matlab] table in ~/.grok/config.toml (backup first).
%             The other agents' MCP server is set up by the installer in step 6.
%     Step 6  Register the skills: runs REGISTERMATLABSKILLS with your saved choices
%             (the required group model-based-design-core when Simulink is installed,
%             plus the groups you chose). It runs the installer's
%             "configure" for Claude Code, Codex and GitHub Copilot and copies the
%             same skills for Cursor and Grok Build. Every run deletes the marked copies and copies
%             them again, so do not edit them. Folders without a marker are left alone.
%     Step 7  Run tests: the toolkits, Cursor's and Grok Build's skills and MCP entries (when
%             found), and each agent the installer set up.
%     Then    A summary, and an offer to register user-level skills now
%             (REGISTERMATLABSKILLS with Scope="user": choose the skill groups).
%
%   The paths found here are saved with SETPREF (group "MatlabAgenticToolkits")
%   so that CHOOSEMATLABSKILLS and REGISTERMATLABSKILLS can find
%   the toolkits later.
%
%   Name-Value options:
%     MatlabRoot          MATLAB installation that gets the toolboxes (the installer's
%                         --matlab-root). To use several MATLAB releases, run setup
%                         from each, or once per MatlabRoot.
%                         Default: matlabroot (on macOS this is the .app bundle).
%                         Must be R2023a or later, like the MATLAB running setup.
%     InstallerPath       Use an installer you already downloaded instead of
%                         downloading the latest release. Default: "" (download).
%     SkipInstall         true = do not run "install" (only re-check the agents, the
%                         skills and the tests). Default: false.
%     ReplaceSkillCopies  true = a folder in ~/.cursor/skills with the same name as a
%                         MATLAB skill, but without the marker, is moved to
%                         ~/.cursor/skills-backup/<time>/ and replaced. false = it is
%                         left alone. Default: true.
%     FixStartup          true = offer to comment out old SATK lines in startup.m.
%                         false = only report them. Default: true.
%     DisableTelemetry    Pass --disable-telemetry to the installer. Default: false.
%     AskRegisterSkills   true = at the end, ask whether to register user-level skills.
%                         Default: true.
%
%   See also REGISTERMATLABSKILLS, CHOOSEMATLABSKILLS.

arguments
    agents (1,:) string = strings(1, 0)
    opts.MatlabRoot (1,1) string = string(matlabroot)
    opts.InstallerPath (1,1) string = ""
    opts.SkipInstall (1,1) logical = false
    opts.ReplaceSkillCopies (1,1) logical = true
    opts.FixStartup (1,1) logical = true
    opts.DisableTelemetry (1,1) logical = false
    opts.AskRegisterSkills (1,1) logical = true
end
import agentSetup.internal.*
import agentSetup.internal.util.*

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("setupMatlabAgents:oldRelease", "setupMatlabAgents needs MATLAB R2023a or later. This is R%s.", version("-release"));
end
% The MATLAB that the agents use (MatlabRoot) must be R2023a or later too.
targetRel = matlabRootRelease(opts.MatlabRoot);

plat = detectPlatform();
[mode, explicitInstallerAgent] = parseAgents(agents);
useInstaller = mode == "all";     % "all": every agent. "Cursor": Cursor and Grok Build only.
agentText = ternary(useInstaller, "all coding agents", "Cursor and Grok Build");

t0 = tic;
printBanner("MATLAB & Simulink Agentic Toolkits -> " + agentText + " (install or update)");
setupDir = fullfile(plat.home, ".matlab-agentic-setup");
summary = strings(0, 2);               % [step, result] for the final table
if nargout > 0, setupInfo = struct(); end

components = struct( ...
    "name", {"MATLAB Agentic Toolkit", "Simulink Agentic Toolkit", "MATLAB MCP Server", "Agentic Toolkit Installer"}, ...
    "repo", {"matlab-agentic-toolkit", "simulink-agentic-toolkit", "matlab-mcp-server", "agentic-toolkit-installer"});

%% ---------------------------------------------------------------- Step 1
printStep(1, "Existing toolkits");
found = installerAgentsFound(plat);
if useInstaller
    printKV("Agents to set up", "every agent found on this computer");
    printKV("Installer agents found", ternary(isempty(found), "none (Claude Code, Codex, GitHub Copilot)", strjoin(found, ", ")));
    if explicitInstallerAgent
        printInfo("The MathWorks installer sets up every supported agent it finds (Claude Code, Codex,");
        printInfo("GitHub Copilot), not only the one you named. Cursor and Grok Build are set up too when installed.");
    end
else
    printKV("Agents to set up", "Cursor and Grok Build only (each one found on this computer)");
end
before = readInstalled(plat, setupDir, opts.InstallerPath);
printKV("Installed in", ternary(before.storage == "", "(nothing installed yet)", before.storage));
reportManaged(installerManaged(before.storage), useInstaller);
mwSkills = legacy.mathworksSkillNames(plat, before.storage);   % to spot unmarked copies of them
previous = legacy.findPreviousInstall(plat, mwSkills);
legacy.reportPreviousInstall(previous);
printInfo("Checking GitHub for the latest releases ...");
latest = latestReleases([components.repo]);
fprintf("\n  %-27s %-16s %-16s %s\n", "Component", "Installed", "Latest", "Action");
fprintf("  %s\n", repmat('-', 1, 76));
nChanges = 0;
for c = components
    inst = versionOf(before.versions, c.repo);
    newest = versionOf(latest, c.repo);
    if inst == ""
        action = "install";
    elseif newest == ""
        action = "reinstall (latest unknown)";
    elseif inst == newest
        action = "up to date";
    else
        action = "replace " + inst + " -> " + newest;
    end
    if action ~= "up to date", nChanges = nChanges + 1; end
    fprintf("  %-27s %-16s %-16s %s\n", c.name, ternary(inst == "", "-", inst), ...
        ternary(newest == "", "unknown", newest), action);
end
fprintf("\n");
if before.storage == ""
    printInfo("First install: the toolkits will be downloaded and installed.");
    question = "Install the MATLAB & Simulink Agentic Toolkits for " + agentText + "?";
elseif nChanges == 0
    printOK("Everything is up to date.");
    question = "Everything is already up to date. Run the installer again anyway?";
else
    printInfo("The toolkits are updated in place (MathWorks' recommended update): the old");
    printInfo("versions above are replaced. Nothing is uninstalled.");
    question = "Update the toolkits listed above? The old versions will be replaced.";
end
if opts.SkipInstall
    printInfo("SkipInstall = true: the installer will not be run.");
    question = "Re-check " + agentText + ", the core skills and the tests (no install)?";
end
if ~isempty(previous)
    question = question + " The previous installation found above is removed first.";
end
if askChoice("Install or update", question, ["Install/Update", "Cancel"], "Install/Update") ~= "Install/Update"
    printWarn("Cancelled: nothing was changed.");
    return
end
fprintf("\n");
legacy.checkStartupFile(opts.FixStartup);
hadPrevious = ~isempty(previous);
if hadPrevious
    % Remove it here, from MATLAB, as the manual-install guide does: the installer
    % removes it only when run interactively, and is slow or hangs doing so. What is
    % left afterwards is caught in step 4, which then shows the terminal steps.
    previous = legacy.removePreviousInstall(plat, mwSkills);
end
summary(end+1, :) = ["1 Existing toolkits", ternary(before.storage == "", "first install", ...
    sprintf("%d to install or replace", nChanges)) + ternary(~hadPrevious, "", ...
    ternary(isempty(previous), ", previous installation removed", ", previous installation partly removed"))];

%% ---------------------------------------------------------------- Step 2
printStep(2, "System");
mlRoot = char(opts.MatlabRoot);
rel = version("-release");
simVer = ver("simulink");
hasSimulink = ~isempty(simVer) && license("test", "Simulink");

printKV("Operating system", plat.label + ", " + osVersion());
printKV("Installer file", plat.asset);
printKV("MATLAB", "R" + rel + "  (" + string(version) + ")");
printKV("matlabroot", mlRoot);
if ~samePath(mlRoot, matlabroot)
    printKV("MatlabRoot release", targetRel);
end
if isempty(simVer)
    printKV("Simulink", "not installed (MATLAB-only setup)");
else
    printKV("Simulink", "version " + simVer(1).Version + ternary(hasSimulink, ", licensed", ", no licence available"));
end
printKV("Home folder", plat.home);
cursorApp = findCursor();
printKV("Cursor", ternary(cursorApp == "", "not found: skipped (install it, then run setup again)", cursorApp));
grokExe = findGrok();   % Grok Build CLI: set up like Cursor, by these scripts
printKV("Grok Build CLI", ternary(grokExe == "", "not found: skipped (install it, then run setup again)", grokExe));
claudeExe = findClaudeCli(plat);
if useInstaller
    printKV("Claude Code", ternary(claudeExe == "", "not found", claudeExe));
    printKV("Codex", ternary(findOnPath("codex") == "", "not found", findOnPath("codex")));
    printKV("GitHub Copilot CLI", ternary(findOnPath("copilot") == "", "not found", findOnPath("copilot")));
end

if ~isfolder(mlRoot)
    error("setupMatlabAgents:badRoot", "MatlabRoot does not exist: %s", mlRoot);
end
printOK("System checked.");
summary(end+1, :) = ["2 System", targetRel + ternary(hasSimulink, " + Simulink", " (no Simulink)") + ", " + plat.label];

%% ---------------------------------------------------------------- Step 3
printStep(3, "Download the agentic installer");
if ~isfolder(setupDir), mkdir(setupDir); end
installer = char(opts.InstallerPath);
if installer == ""
    installer = fullfile(setupDir, plat.exeName);
    url = "https://github.com/matlab/agentic-toolkit-installer/releases/latest/download/" + plat.asset;
    printInfo("Downloading " + url);
    printInfo("        to  " + installer);
    try
        websave(installer, url, weboptions("Timeout", 180));
    catch err
        error("setupMatlabAgents:downloadFailed", ...
            "Could not download the Agentic Toolkit Installer from GitHub: %s\n" + ...
            "Check your internet connection (and proxy), then run setup again. Or download %s\n" + ...
            "from github.com/matlab/agentic-toolkit-installer/releases yourself and run\n" + ...
            "setupMatlabAgents(InstallerPath=""<downloaded file>"").", err.message, plat.asset);
    end
    d = dir(installer);
    printOK(sprintf("Downloaded (%.1f MB).", d.bytes / 1e6));
elseif ~isfile(installer)
    error("setupMatlabAgents:noInstaller", "InstallerPath not found: %s", installer);
else
    printInfo("Using the installer you gave: " + installer);
end
if ~plat.isWindows
    [~, ~] = system(sprintf('chmod +x %s', q(installer)));
    if plat.isMac   % files fetched outside a browser are normally not quarantined; clear it just in case
        [~, ~] = system(sprintf('xattr -d com.apple.quarantine %s 2>/dev/null', q(installer)));
    end
end
instVer = installerVersion(installer);
printKV("Installer version", ternary(instVer == "", "(unknown)", instVer));
summary(end+1, :) = ["3 Download installer", ternary(instVer == "", "done", instVer)];

%% ---------------------------------------------------------------- Step 4
printStep(4, "Install the agentic toolkits");
if ~opts.SkipInstall
    % Skill links made by older versions of these scripts: remove them first, so they
    % are not in the installer's way.
    if before.storage ~= ""
        legacy.cleanUpOldSetup(fullfile(plat.home, [".agents", ".claude", ".cursor"], "skills"), ...
            fullfile(before.storage, "toolkits"));
    end
    cmd = sprintf('%s install --non-interactive --skip-configure --matlab-root=%s', q(installer), q(mlRoot));
    if opts.DisableTelemetry, cmd = cmd + " --disable-telemetry"; end
    printInfo("Running the installer (this can take a few minutes; its output follows):");
    fprintf("\n");
    [status, out] = system(char(cmd), "-echo");
    fprintf("\n");
    if status ~= 0
        % The installer will not remove a previous installation unattended
        % (matlab/agentic-toolkit-installer issue #12).
        if ~isempty(regexp(out, "(?i)previous install|migrat", "once"))
            legacy.printPreviousInstallHelp(installer, mlRoot, plat, mode, opts);
            error("setupMatlabAgents:previousInstall", ...
                "The installer must remove a previous installation first. Follow the steps above.");
        end
        if ~isempty(previous)
            printInfo("Step 1 found a previous installation. If the output above is about it, run the");
            printInfo("installer yourself once in a terminal: " + q(installer) + " install --skip-configure");
        end
        error("setupMatlabAgents:installFailed", ...
            "The installer exited with code %d. See its output above.", status);
    end
    printOK("Installer finished.");
    % The installer finishes without error even when it did not find this MATLAB;
    % then it installed no MATLAB toolboxes (shareMATLABSession, satk_doctor).
    if contains(out, "Unable to find MATLAB", "IgnoreCase", true) || ...
            ~contains(out, "Installing toolkits for R", "IgnoreCase", true)
        printWarn("The installer output does not show 'Installing toolkits for R20xx': it may not have");
        printWarn("found MATLAB at " + string(mlRoot) + ", so the MATLAB toolboxes may be missing.");
        printWarn("Check the output above. If it says 'Unable to find MATLAB', run setup again with");
        printWarn("MatlabRoot set to your MATLAB installation (not its bin folder).");
    end
else
    printInfo("SkipInstall = true: not running 'install'.");
end

[after, statusOut] = installerStatus(installer);
if after.storage == ""
    fprintf("%s\n", indent(statusOut));
    error("setupMatlabAgents:noStorage", ...
        "Could not find the 'Storage:' line in the installer status output (shown above).");
end
fprintf("\n  %-27s %-16s %s\n", "Component", "Before", "After");
fprintf("  %s\n", repmat('-', 1, 60));
for c = components(1:3)
    was = versionOf(before.versions, c.repo);
    now_ = versionOf(after.versions, c.repo);
    fprintf("  %-27s %-16s %s%s\n", c.name, ternary(was == "", "-", was), ternary(now_ == "", "-", now_), ...
        ternary(was ~= "" && was ~= now_, "   (updated)", ""));
end
fprintf("\n");

paths.storage    = after.storage;
paths.mcpServer  = fullfile(after.storage, "bin", plat.serverName);
paths.toolkits   = fullfile(after.storage, "toolkits");
paths.matlabTK   = fullfile(paths.toolkits, "matlab-agentic-toolkit");
paths.simulinkTK = fullfile(paths.toolkits, "simulink-agentic-toolkit");
paths.toolsJson  = fullfile(paths.simulinkTK, "tools", "tools.json");
paths.matlabToolsJson = fullfile(paths.matlabTK, "tools-catalog", "matlab-core", "tools.json");
printKV("Storage folder", paths.storage);
if ~isfile(paths.mcpServer) || ~isfolder(paths.matlabTK)
    error("setupMatlabAgents:missingParts", ...
        "The MCP server or MATLAB toolkit is missing from %s. Run setup again without SkipInstall.", paths.storage);
end
useSimulink = hasSimulink && isfile(paths.toolsJson) && isfolder(paths.simulinkTK);
if plat.isMac   % Gatekeeper must not block the server when an agent starts it
    [~, ~] = system(sprintf('xattr -d com.apple.quarantine %s 2>/dev/null', q(paths.mcpServer)));
end

% Remember everything for chooseMatlabSkills and registerMatlabSkills.
if ispref('ClaudeAgenticToolkits'), rmpref('ClaudeAgenticToolkits'); end   % older name
setpref('MatlabAgenticToolkits', ...
    {'StorageFolder', 'ToolkitsFolder', 'MatlabToolkit', 'SimulinkToolkit', 'McpServer', ...
     'ToolsJson', 'InstallerPath', 'MatlabRoot', 'UseSimulink', 'Agents', 'SetupDate'}, ...
    {paths.storage, paths.toolkits, paths.matlabTK, paths.simulinkTK, paths.mcpServer, ...
     paths.toolsJson, installer, mlRoot, useSimulink, char(mode), char(datetime("now"))});
printOK("Saved the paths for chooseMatlabSkills and registerMatlabSkills.");
summary(end+1, :) = ["4 Install toolkits", ternary(opts.SkipInstall, "skipped (SkipInstall)", ...
    strjoin([versionOf(after.versions, "matlab-agentic-toolkit"), versionOf(after.versions, "simulink-agentic-toolkit")], ", "))];

%% ---------------------------------------------------------------- Step 5
printStep(5, "Set up the MCP server");
% Built from state.yaml exactly as the installer's configure builds the "matlab"
% entry for the agents it supports: no --matlab-root, no other options.
serverArgs = installerServerArgs(paths.storage);
if isempty(serverArgs) && useSimulink          % no state.yaml: at least the Simulink tools
    serverArgs = ["--extension-file", string(paths.toolsJson)];
end
if (opts.DisableTelemetry || installerTelemetryOff(paths.storage)) && ~any(serverArgs == "--disable-telemetry")
    serverArgs(end+1) = "--disable-telemetry";
end
mcpFile = fullfile(plat.home, ".cursor", "mcp.json");
fprintf("\n  Cursor\n");
if cursorApp == ""
    mcpResult = "skipped";
    printInfo("Cursor not found: skipped, the same way the installer skips agents it does not find.");
    summary(end+1, :) = ["5 Cursor MCP", "skipped (Cursor not found)"];
else
    printKV("MCP config", mcpFile);
    [mcpResult, mcpMsg] = json.setServer(mcpFile, "matlab", paths.mcpServer, serverArgs);
end
switch mcpResult
    case "skipped"
        % nothing to do
    case "already"
        printOK("MCP server 'matlab' is already in mcp.json with these paths: nothing to change.");
        summary(end+1, :) = ["5 Cursor MCP", "already configured"];
    case {"added", "updated"}
        printOK("MCP server 'matlab' " + mcpResult + " in mcp.json (all projects)." + mcpMsg);
        summary(end+1, :) = ["5 Cursor MCP", mcpResult];
    otherwise
        printWarn(mcpMsg);
        printInfo("Add this entry under ""mcpServers"" in " + mcpFile + " yourself:");
        fprintf("\n%s\n\n", indent(json.serverEntryText(paths.mcpServer, serverArgs)));
        summary(end+1, :) = ["5 Cursor MCP", "WARN: not configured"];
end
grokFile = fullfile(plat.home, ".grok", "config.toml");
fprintf("\n  Grok Build CLI\n");
if grokExe == ""
    printInfo("Grok Build CLI not found: skipped, the same way the installer skips agents it does not find.");
    summary(end+1, :) = ["5 Grok Build MCP", "skipped (Grok Build CLI not found)"];
else
    printKV("MCP config", grokFile);
    [grokResult, grokMsg] = toml.setServer(grokFile, "matlab", paths.mcpServer, serverArgs);
    switch grokResult
        case "already"
            printOK("MCP server 'matlab' is already in config.toml with these paths: nothing to change.");
            summary(end+1, :) = ["5 Grok Build MCP", "already configured"];
        case {"added", "updated"}
            printOK("MCP server 'matlab' " + grokResult + " in config.toml (all projects)." + grokMsg);
            summary(end+1, :) = ["5 Grok Build MCP", grokResult];
        otherwise
            printWarn(grokMsg);
            summary(end+1, :) = ["5 Grok Build MCP", "WARN: not configured"];
    end
end
if useInstaller
    fprintf("\n  Claude Code, Codex, GitHub Copilot\n");
    printInfo("Set up by the MathWorks installer's configure in step 6, together with the skills.");
end

%% ---------------------------------------------------------------- Step 6
printStep(6, "Register the skills");
printInfo("The required groups plus your saved choices (change them with registerMatlabSkills).");
try
    reg = registerMatlabSkills(Scope="user", Choose=false, Source="local", ShowBanner=false, ...
        ReplaceSkillCopies=opts.ReplaceSkillCopies);
catch err
    printWarn("Registering the skills failed: " + err.message);
    reg = struct("skills", strings(0, 3), "installer", "WARN: failed", "cursor", struct("copied", 0), ...
        "grok", struct("copied", 0));
end
if ~isfield(reg.cursor, "copied"), reg.cursor.copied = 0; end
if ~isfield(reg, "grok") || ~isfield(reg.grok, "copied"), reg.grok = struct("copied", 0); end
if useInstaller
    summary(end+1, :) = ["6 Installer agents", ternary(reg.installer == "", "not run", reg.installer)];
end
summary(end+1, :) = ["6 Cursor skills", ternary(cursorApp == "", "skipped (Cursor not found)", ...
    sprintf("%d copied to ~/.cursor/skills", reg.cursor.copied))];
summary(end+1, :) = ["6 Grok Build skills", ternary(grokExe == "", "skipped (Grok Build CLI not found)", ...
    sprintf("%d copied to ~/.grok/skills", reg.grok.copied))];

%% ---------------------------------------------------------------- Step 7
printStep(7, "Run tests");
tests = strings(0, 3);                 % [result, check, detail]
tests(end+1, :) = testRow(isfile(paths.mcpServer), "MCP server program", paths.mcpServer);
tests(end+1, :) = testRow(isfolder(paths.matlabTK), "MATLAB Agentic Toolkit", paths.matlabTK);
tests(end+1, :) = testRow(isfile(paths.matlabToolsJson), "MATLAB tools.json", paths.matlabToolsJson);
if useSimulink
    tests(end+1, :) = testRow(isfolder(paths.simulinkTK), "Simulink Agentic Toolkit", paths.simulinkTK);
    tests(end+1, :) = testRow(isfile(paths.toolsJson), "Simulink tools.json", paths.toolsJson);
end
cursorSkills = fullfile(plat.home, ".cursor", "skills");
nMarked = numel(markedFolders(cursorSkills, ".mathworks-managed"));
nWanted = size(reg.skills, 1);
if cursorApp == ""
    tests(end+1, :) = ["SKIP", "Cursor", "not found on this computer: not set up"];
else
    tests(end+1, :) = testRow(nWanted > 0 && nMarked == nWanted, "Cursor skills", ...
        sprintf("%d of %d in ~/.cursor/skills", nMarked, nWanted));
    [ok, detail] = json.checkServer(mcpFile, "matlab", paths.mcpServer);
    tests(end+1, :) = testRow(ok, "Cursor MCP in mcp.json", detail);
end
if grokExe == ""
    tests(end+1, :) = ["SKIP", "Grok Build CLI", "not found on this computer: not set up"];
else
    nGrok = numel(markedFolders(fullfile(plat.home, ".grok", "skills"), ".mathworks-managed"));
    tests(end+1, :) = testRow(nWanted > 0 && nGrok == nWanted, "Grok Build skills", ...
        sprintf("%d of %d in ~/.grok/skills", nGrok, nWanted));
    [ok, detail] = toml.checkServer(grokFile, "matlab", paths.mcpServer);
    tests(end+1, :) = testRow(ok, "Grok Build MCP in config", detail);
end
if useInstaller
    configured = installerAgentStatus(installer);
    if isempty(configured)
        tests(end+1, :) = ["WARN", "Installer agents", "none set up (no Claude Code, Codex or GitHub Copilot found)"];
    end
    for k = 1:size(configured, 1)
        tests(end+1, :) = [ternary(contains(configured(k, 2), "MCP configured"), "PASS", "WARN"), ...
            configured(k, 1), configured(k, 2)]; %#ok<AGROW>
    end
    if claudeExe ~= ""
        regInfo = mcpRegistration(claudeExe);
        if regInfo.found
            connected = contains(lower(regInfo.status), "connected") && ~contains(lower(regInfo.status), "fail");
            tests(end+1, :) = [ternary(connected, "PASS", "WARN"), "Claude Code MCP connects", regInfo.status];
        end
    end
end
rehash toolboxcache
hasShare = exist("shareMATLABSession", "file") > 0;
tests(end+1, :) = [ternary(hasShare, "PASS", "WARN"), "shareMATLABSession", ...
    ternary(hasShare, "available", "not found yet: restart MATLAB")];

for k = 1:size(tests, 1)
    fprintf("  [%-4s] %-26s %s\n", tests(k, 1), tests(k, 2), tests(k, 3));
end
nFail = sum(tests(:, 1) == "FAIL");
nWarn = sum(tests(:, 1) == "WARN");
summary(end+1, :) = ["7 Run tests", sprintf("%d passed, %d warnings, %d failed", ...
    sum(tests(:, 1) == "PASS"), nWarn, nFail)];

%% ---------------------------------------------------------------- Summary
fprintf("\n%s\n  Summary (%.0f s)\n%s\n", repmat('=', 1, 78), toc(t0), repmat('=', 1, 78));
for k = 1:size(summary, 1)
    fprintf("  %-26s %s\n", summary(k, 1), summary(k, 2));
end
if nFail > 0
    printWarn("Some tests failed: see Step 7 above.");
end
if opts.AskRegisterSkills
    askToRegisterSkills();
end

% Last, and short, so it is not lost after the skill registration output.
agentNames = strings(1, 0);
if useInstaller
    agentNames = configured(contains(configured(:, 2), "MCP configured"), 1).';
end
if cursorApp ~= "", agentNames(end+1) = "Cursor"; end
if grokExe ~= "", agentNames(end+1) = "Grok Build"; end
fprintf("\n%s\n", repmat('=', 1, 78));
fprintf("  Toolkits installed.\n");
if isempty(agentNames)
    fprintf("  No coding agent was found to set up.\n");
else
    fprintf("  Agents set up: %s%s.\n", strjoin(agentNames, ", "), ...
        ternary(useSimulink, ", with the required skills registered", ""));
end
fprintf("\n  Next steps:\n");
fprintf("    1. Restart MATLAB%s.\n", ternary(useSimulink, ", then run satk_doctor", ""));
fprintf("    2. Restart your coding agent.\n");
fprintf("    3. Try working with MATLAB from your agent.\n");
fprintf("%s\n\n", repmat('=', 1, 78));

if nargout > 0
    setupInfo = paths;
    setupInfo.platform = plat;
    setupInfo.mode = mode;
    setupInfo.versions = after.versions;
    setupInfo.claudeCli = claudeExe;
    setupInfo.cursor = cursorApp;
    setupInfo.grok = grokExe;
    setupInfo.mcpFile = mcpFile;
    setupInfo.skills = reg;
    setupInfo.tests = tests;
end
end

%% ======================================================================
%% Agents
%% ======================================================================

function found = installerAgentsFound(plat)
% The agents the MathWorks installer can set up that are on this computer.
import agentSetup.internal.util.*
found = strings(1, 0);
if findClaudeCli(plat) ~= "" || isfolder(fullfile(plat.home, ".claude")), found(end+1) = "Claude Code"; end
if findOnPath("codex") ~= "" || isfolder(fullfile(plat.home, ".codex")), found(end+1) = "Codex"; end
if findOnPath("copilot") ~= "" || isfolder(fullfile(plat.home, ".copilot")), found(end+1) = "GitHub Copilot"; end
end

function rows = installerAgentStatus(installer)
% [agent, user settings] for each agent in the installer's "status" output, e.g.
% ["Claude Code", "MCP configured, 2 active skill groups"].
import agentSetup.internal.util.*
rows = strings(0, 2);
[st, out] = system(sprintf('%s status', q(installer)));
if st ~= 0, return; end
tok = regexp(stripTerminalCodes(out), "\n  (\S[^\n]*?)\s*(?:\([^)\n]*\))?\n    User Settings:\s*([^\n]*)", "tokens");
for k = 1:numel(tok)
    rows(end+1, :) = [string(tok{k}{1}), strtrim(string(tok{k}{2}))]; %#ok<AGROW>
end
end

%% ======================================================================
%% What the MathWorks installer manages
%% ======================================================================

function m = installerManaged(storage)
% What the MathWorks installer itself manages, from its state.yaml (written when
% its own "configure" step has run):
%   m.dirs    the agent folders it copies skills into (".claude", ".codex", ...)
%   m.groups  the skill groups it set up there
import agentSetup.internal.*
m = struct("dirs", strings(1, 0), "groups", strings(1, 0));
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yaml.listItems(fileread(stateFile));
base = "agentic-registrations/";
m.dirs = unique(items(items(:, 1) == base + "agent-skills/user/directories", 2), "stable").';
m.groups = unique(items(startsWith(items(:, 1), base + "agent-skills/user/skill-groups/"), 2), "stable").';
end

function args = installerServerArgs(storage)
% The "matlab" MCP server arguments recorded in the installer's state.yaml, in the
% form configure writes them: any saved args, then "--extension-file <file>" for each
% extension (paths are relative to the storage folder).
import agentSetup.internal.*
args = strings(1, 0);
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yaml.listItems(fileread(stateFile));
unq = @(v) strip(strip(strtrim(v), """"), "'");
saved = items(items(:, 1) == "mcp-servers/matlab/args", 2);
for a = saved.'
    args(end+1) = unq(a); %#ok<AGROW>
end
ext = items(items(:, 1) == "mcp-servers/matlab/extensions" & startsWith(items(:, 2), "path:"), 2);
for e = ext.'
    args(end+1:end+2) = ["--extension-file", string(fullfile(storage, unq(extractAfter(e, "path:"))))];
end
end

function tf = installerTelemetryOff(storage)
% True when the installer's state.yaml says telemetry was turned off
% ("disable-telemetry: true"), so the Cursor entry matches the installer's entries.
stateFile = fullfile(storage, "state.yaml");
tf = storage ~= "" && isfile(stateFile) && ...
    ~isempty(regexp(fileread(stateFile), "^disable-telemetry:\s*true\s*$", "once", "lineanchors"));
end

function reportManaged(m, useInstaller)
import agentSetup.internal.util.*
if isempty(m.dirs), return; end
printInfo("The MathWorks installer already set up skills on this computer:");
printKV("  Skill folders", strjoin("~/" + m.dirs + "/skills", ", "));
printKV("  Skill groups", strjoin(m.groups, ", "));
if useInstaller
    printInfo("Setup runs its configure again in step 6, with your chosen skill groups.");
else
    printInfo("Cursor and Grok Build only: setup leaves these to the installer.");
end
end

%% ======================================================================
%% Toolkit versions
%% ======================================================================

function info = readInstalled(plat, setupDir, installerPath)
% What is installed now: storage folder and versions (map repo -> version).
% Uses the installer's own "status" when an installer is already on this computer,
% otherwise the installer's state.yaml in its default storage folder.
info = struct("storage", "", "versions", containers.Map());
cands = strings(1, 0);
if installerPath ~= "", cands(end+1) = installerPath; end
saved = savedPref("InstallerPath");
if saved ~= "", cands(end+1) = saved; end
cands(end+1) = string(fullfile(setupDir, plat.exeName));
for c = cands
    if isfile(c)
        info = installerStatus(c);
        if info.storage ~= "", return; end
    end
end
for storage = defaultStorageFolders(plat)
    stateFile = fullfile(storage, "state.yaml");
    if ~isfile(stateFile), continue; end
    info.storage = storage;
    tok = regexp(fileread(stateFile), "\n    ([a-z-]+):\s*\n\s+version:\s*(\S+)", "tokens");
    for k = 1:numel(tok)
        if ~isKey(info.versions, tok{k}{1}), info.versions(tok{k}{1}) = string(tok{k}{2}); end
    end
    return
end
end

function [info, out] = installerStatus(installer)
% Parse "status": the Storage line and the "name @ version" toolkit lines.
import agentSetup.internal.util.*
info = struct("storage", "", "versions", containers.Map());
[st, out] = system(sprintf('%s status', q(installer)));
if st ~= 0, return; end
tok = regexp(out, "Storage:\s*([^\r\n]+)", "tokens", "once");
if ~isempty(tok), info.storage = string(strtrim(tok{1})); end
tok = regexp(out, "\n\s+([a-z-]+-(?:toolkit|server)) @ (\S+)", "tokens");
for k = 1:numel(tok)
    if ~isKey(info.versions, tok{k}{1}), info.versions(tok{k}{1}) = string(tok{k}{2}); end
end
v = installerVersion(installer);
if v ~= "", info.versions('agentic-toolkit-installer') = v; end
end

function v = installerVersion(installer)
% "github.com/matlab/agentic-toolkit-installer v0.4.0" -> "v0.4.0"
import agentSetup.internal.util.*
v = "";
[st, out] = system(sprintf('%s version', q(installer)));
if st ~= 0, return; end
tok = regexp(out, "(v\d+\.\d+\S*)", "tokens", "once");
if ~isempty(tok), v = string(tok{1}); end
end

function latest = latestReleases(repos)
% Latest release tag of each github.com/matlab/<repo> ("" if GitHub cannot be reached).
import agentSetup.internal.util.*
latest = containers.Map();
o = weboptions("ContentType", "json", "Timeout", 15, ...
    "HeaderFields", {'User-Agent', 'MATLAB-setupMatlabAgents'; 'Accept', 'application/vnd.github+json'});
for r = repos
    try
        rel = webread("https://api.github.com/repos/matlab/" + r + "/releases/latest", o);
        latest(char(r)) = string(rel.tag_name);
    catch err
        printWarn("Could not get the latest " + r + " release: " + err.message);
    end
end
end

function v = versionOf(map, repo)
if isKey(map, char(repo)), v = string(map(char(repo))); else, v = ""; end
end

function folders = defaultStorageFolders(plat)
% Where the Agentic Toolkit Installer keeps its data by default on each OS.
folders = [ ...
    string(fullfile(plat.home, "Library", "Application Support", "MathWorks", "Agentic Toolkits", "v1")), ...
    string(fullfile(getenv("APPDATA"), "MathWorks", "Agentic Toolkits", "v1")), ...        % Windows (Roaming)
    string(fullfile(getenv("LOCALAPPDATA"), "MathWorks", "Agentic Toolkits", "v1")), ...   % fallback
    string(fullfile(plat.home, ".MathWorks", "AgenticToolkits", "v1")), ...                 % Linux
    string(fullfile(plat.home, ".local", "share", "MathWorks", "Agentic Toolkits", "v1"))];   % Linux, older installers
saved = savedPref("StorageFolder");
if saved ~= "", folders = [saved, folders]; end
end

function v = savedPref(name)
% A path saved by an earlier setup run (new group name first, then the old one).
v = "";
for group = ["MatlabAgenticToolkits", "ClaudeAgenticToolkits"]
    if ispref(group, name)
        v = string(getpref(group, name));
        return
    end
end
end

%% ======================================================================
%% System
%% ======================================================================

function plat = detectPlatform()
% Work out OS/arch, the installer asset name for it and the user's home folder.
import agentSetup.internal.util.*
arch = computer("arch");
plat.isWindows = ispc;
plat.isMac = ismac;
plat.home = homeFolder();
switch arch
    case "maca64"
        plat.label = "macOS (Apple Silicon)";  plat.asset = "agentic-toolkit-installer-macos-arm64";
    case "maci64"
        plat.label = "macOS (Intel)";          plat.asset = "agentic-toolkit-installer-macos-x64";
    case "glnxa64"
        plat.label = "Linux (x64)";            plat.asset = "agentic-toolkit-installer-linux-x64";
    case "win64"
        plat.label = "Windows (x64)";          plat.asset = "agentic-toolkit-installer-windows-x64.exe";
    otherwise
        error("setupMatlabAgents:unsupportedOS", "Unsupported platform: %s", arch);
end
if plat.isWindows
    plat.exeName = "agentic-toolkit-installer.exe";
    plat.serverName = "matlab-mcp-server.exe";
else
    plat.exeName = "agentic-toolkit-installer";
    plat.serverName = "matlab-mcp-server";
end
end

function rel = matlabRootRelease(root)
% Release ("R2026b") of the MATLAB installation at root. Errors when root is not a
% MATLAB installation, or is older than R2023a: these scripts and the toolkits they
% set up support R2023a and later only.
import agentSetup.internal.util.*
root = tidyPath(root);
if samePath(root, matlabroot)
    rel = "R" + string(version("-release"));
    return
end
if ~isfolder(root)
    error("setupMatlabAgents:badRoot", "MatlabRoot does not exist: %s", root);
end
rel = "";
info = fullfile(root, "VersionInfo.xml");
if isfile(info)
    tok = regexp(fileread(info), "<release>\s*(R\d{4}[ab])\s*</release>", "tokens", "once");
    if ~isempty(tok), rel = string(tok{1}); end
end
if rel == ""
    hint = "";
    if endsWith(lower(root), ["/bin", "\bin"])
        hint = " Do not include the bin folder.";
    end
    error("setupMatlabAgents:badRoot", ...
        "MatlabRoot is not a MATLAB installation (no release in VersionInfo.xml): %s.%s", root, hint);
end
if rel < "R2023a"
    error("setupMatlabAgents:oldRelease", ...
        "MatlabRoot is MATLAB %s. These scripts need MATLAB R2023a or later: %s", rel, root);
end
end

function v = osVersion()
% Operating system name and version, e.g. "macOS 15.4", "Microsoft Windows [Version 10.0.22631]".
v = "version unknown";
try
    if ismac
        [st, out] = system('sw_vers -productVersion');
        if st == 0, v = "macOS " + strtrim(string(out)); end
    elseif ispc
        [st, out] = system('ver');
        if st == 0, v = strtrim(string(out)); end
    elseif isfile("/etc/os-release")
        tok = regexp(fileread("/etc/os-release"), 'PRETTY_NAME="?([^"\n]+)', "tokens", "once");
        if ~isempty(tok), v = string(tok{1}); end
    end
catch
    % keep "version unknown"
end
end

%% ======================================================================
%% Cursor
%% ======================================================================

function app = findCursor()
% Where Cursor is installed ("" if not found): the app, or else its "cursor" command.
import agentSetup.internal.util.*
app = "";
if ismac
    for c = ["/Applications/Cursor.app", string(fullfile(homeFolder(), "Applications", "Cursor.app"))]
        if isfolder(c), app = c; return; end
    end
    [st, out] = system("command -v cursor 2>/dev/null");
elseif ispc
    c = string(fullfile(getenv("LOCALAPPDATA"), "Programs", "cursor", "Cursor.exe"));
    if isfile(c), app = c; return; end
    [st, out] = system("where cursor 2>nul");
else
    [st, out] = system("command -v cursor 2>/dev/null");
end
if st == 0 && strtrim(string(out)) ~= ""
    lines = splitlines(strtrim(string(out)));
    app = lines(1);
end
end

%% ======================================================================
%% Grok Build CLI
%% ======================================================================

function exe = findGrok()
% Where xAI's Grok Build CLI is installed ("" if not found): its installer puts it
% in ~/.grok/bin; otherwise a "grok" command on the PATH, unless that is the
% unrelated npm package of the same name (a link into node_modules).
import agentSetup.internal.util.*
home = homeFolder();
exe = string(fullfile(home, ".grok", "bin", ternary(ispc, "grok.exe", "grok")));
if isfile(exe), return; end
exe = findOnPath("grok");
if exe == "", return; end
try
    real = string(java.nio.file.Paths.get(char(exe), javaArray("java.lang.String", 0)).toRealPath( ...
        javaArray("java.nio.file.LinkOption", 0)).toString());
catch
    real = exe;
end
if contains(real, "node_modules"), exe = ""; end
end

function exe = findClaudeCli(plat)
% Locate the Claude Code CLI (used only to tell whether Claude Code is installed).
import agentSetup.internal.util.*
if plat.isWindows
    cands = {fullfile(plat.home, ".local", "bin", "claude.exe"), ...
             fullfile(getenv("APPDATA"), "npm", "claude.cmd")};
else
    cands = {fullfile(plat.home, ".local", "bin", "claude"), "/opt/homebrew/bin/claude", ...
             "/usr/local/bin/claude", fullfile(plat.home, ".claude", "local", "claude")};
end
for k = 1:numel(cands)
    if isfile(cands{k}), exe = string(cands{k}); return; end
end
exe = findOnPath("claude");
end

function askToRegisterSkills()
% Offer to register user-level skills now: choose the skill groups, then set them up
% for all projects.
import agentSetup.internal.util.*
question = "Register user-level skills now?" + newline + newline + ...
    "User-level skills apply to all projects you work on on this computer.";
if askChoice("Register user-level skills", question, ["Register now", "Later"], "Register now") ~= "Register now"
    printInfo("You can do this later by calling registerMatlabSkills.");
    return
end
try
    registerMatlabSkills(Scope="user");
catch err
    printWarn("registerMatlabSkills failed: " + err.message);
    printInfo("Setup itself finished. Run registerMatlabSkills again later.");
end
end

%% ======================================================================
%% Paths, and links made by older versions of these scripts
%% ======================================================================

function names = markedFolders(folder, markers)
% Names of the sub-folders of folder that contain any of these marker files.
names = strings(1, 0);
if ~isfolder(folder), return; end
for d = dir(folder).'
    if d.isdir && ~startsWith(d.name, ".") && any(isfile(fullfile(folder, d.name, markers)))
        names(end+1) = string(d.name); %#ok<AGROW>
    end
end
end

%% ======================================================================
%% Small helpers
%% ======================================================================

function row = testRow(ok, name, detail)
import agentSetup.internal.util.*
row = [ternary(ok, "PASS", "FAIL"), string(name), string(detail)];
end

function s = indent(txt)
s = strjoin("    " + splitlines(strtrim(string(txt))), newline);
end

%% ======================================================================
%% Claude Code MCP helpers
%% ======================================================================

function reg = mcpRegistration(claudeExe)
% Parse "claude mcp get matlab": scope, status, command and arguments.
import agentSetup.internal.util.*
reg = struct("found", false, "scope", "", "status", "", "command", "", "args", "");
[st, out] = system(sprintf('%s mcp get matlab', q(claudeExe)));
if st ~= 0, return; end
out = stripTerminalCodes(out);
reg.found = true;
reg.scope = outputField(out, "Scope");
reg.status = outputField(out, "Status");
reg.command = outputField(out, "Command");
% The exact command and arguments come from Claude's user config (~/.claude.json,
% where user-scope MCP servers live), because the printed Args line can wrap.
cfgDir = string(getenv("CLAUDE_CONFIG_DIR"));
if cfgDir == "", cfgDir = string(getenv(ternary(ispc, "USERPROFILE", "HOME"))); end
try
    cfg = jsondecode(fileread(fullfile(cfgDir, ".claude.json")));
    server = cfg.mcpServers.matlab;
    reg.command = string(server.command);
    reg.args = strjoin(string(server.args), " ");
catch
    reg.args = outputField(out, "Args");   % fall back to the printed line
end
end

function v = outputField(out, name)
% Value of a "  Name: value" line ("" if there is none).
tok = regexp(out, "\n\s*" + name + ":[ \t]*([^\r\n]*)", "tokens", "once");
if isempty(tok), v = ""; else, v = strtrim(string(tok{1})); end
end
