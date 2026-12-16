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

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("setupMatlabAgents:oldRelease", "setupMatlabAgents needs MATLAB R2023a or later. This is R%s.", version("-release"));
end
% The MATLAB that the agents use (MatlabRoot) must be R2023a or later too.
targetRel = matlabRootRelease(opts.MatlabRoot);

plat = detectPlatform();
[mode, explicitInstallerAgent] = checkAgents(agents);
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
mwSkills = mathworksSkillNames(plat, before.storage);   % to spot unmarked copies of them
previous = findPreviousInstall(plat, mwSkills);
reportPreviousInstall(previous);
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
checkStartupFile(opts.FixStartup);
hadPrevious = ~isempty(previous);
if hadPrevious
    % Remove it here, from MATLAB, as the manual-install guide does: the installer
    % removes it only when run interactively, and is slow or hangs doing so. What is
    % left afterwards is caught in step 4, which then shows the terminal steps.
    previous = removePreviousInstall(plat, mwSkills);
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
        cleanUpOldSetup(fullfile(plat.home, [".agents", ".claude", ".cursor"], "skills"), ...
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
            printPreviousInstallHelp(installer, mlRoot, plat, mode, opts);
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
    [mcpResult, mcpMsg] = configureCursorMcp(mcpFile, paths.mcpServer, serverArgs);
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
        fprintf("\n%s\n\n", indent(mcpEntryText(paths.mcpServer, serverArgs)));
        summary(end+1, :) = ["5 Cursor MCP", "WARN: not configured"];
end
grokFile = fullfile(plat.home, ".grok", "config.toml");
fprintf("\n  Grok Build CLI\n");
if grokExe == ""
    printInfo("Grok Build CLI not found: skipped, the same way the installer skips agents it does not find.");
    summary(end+1, :) = ["5 Grok Build MCP", "skipped (Grok Build CLI not found)"];
else
    printKV("MCP config", grokFile);
    [grokResult, grokMsg] = configureGrokMcp(grokFile, paths.mcpServer, serverArgs);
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
    [ok, detail] = checkCursorMcp(mcpFile, paths.mcpServer);
    tests(end+1, :) = testRow(ok, "Cursor MCP in mcp.json", detail);
end
if grokExe == ""
    tests(end+1, :) = ["SKIP", "Grok Build CLI", "not found on this computer: not set up"];
else
    nGrok = numel(markedFolders(fullfile(plat.home, ".grok", "skills"), ".mathworks-managed"));
    tests(end+1, :) = testRow(nWanted > 0 && nGrok == nWanted, "Grok Build skills", ...
        sprintf("%d of %d in ~/.grok/skills", nGrok, nWanted));
    [ok, detail] = checkGrokMcp(grokFile, paths.mcpServer);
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

function [mode, explicitInstallerAgent] = checkAgents(agents)
% What to set up. No agents given (the default), "all", or any of Claude, Codex or
% Copilot: mode "all", that is every agent the MathWorks installer finds, plus
% Cursor and Grok Build. Only "Cursor" and/or "GrokBuild": mode "Cursor", that is
% Cursor and Grok Build (the agents these scripts set up themselves), each one found.
% The mode is saved as "Cursor" (the name older versions used for this mode).
known = ["Cursor", "GrokBuild", "Claude", "Codex", "Copilot", "all"];
out = strings(1, 0);
for a = agents
    hit = known(strcmpi(known, a));
    if isempty(hit) && any(strcmpi(a, ["Claude Code", "GitHub Copilot", "Grok Build", "Grok"]))
        hit = ternary(strcmpi(a, "Claude Code"), "Claude", ternary(strcmpi(a, "GitHub Copilot"), "Copilot", "GrokBuild"));
    end
    if isempty(hit)
        error("setupMatlabAgents:unknownAgent", ['Unknown agent "%s". Call setupMatlabAgents() to set up ' ...
            'all agents, or setupMatlabAgents("Cursor") or setupMatlabAgents("GrokBuild") for Cursor ' ...
            'and Grok Build only.'], a);
    end
    out(end+1) = hit; %#ok<AGROW>
end
mode = ternary(~isempty(out) && all(ismember(out, ["Cursor", "GrokBuild"])), "Cursor", "all");
explicitInstallerAgent = any(ismember(out, ["Claude", "Codex", "Copilot"]));
end

function found = installerAgentsFound(plat)
% The agents the MathWorks installer can set up that are on this computer.
found = strings(1, 0);
if findClaudeCli(plat) ~= "" || isfolder(fullfile(plat.home, ".claude")), found(end+1) = "Claude Code"; end
if findOnPath("codex") ~= "" || isfolder(fullfile(plat.home, ".codex")), found(end+1) = "Codex"; end
if findOnPath("copilot") ~= "" || isfolder(fullfile(plat.home, ".copilot")), found(end+1) = "GitHub Copilot"; end
end

function rows = installerAgentStatus(installer)
% [agent, user settings] for each agent in the installer's "status" output, e.g.
% ["Claude Code", "MCP configured, 2 active skill groups"].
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
m = struct("dirs", strings(1, 0), "groups", strings(1, 0));
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yamlListItems(fileread(stateFile));
base = "agentic-registrations/";
m.dirs = unique(items(items(:, 1) == base + "agent-skills/user/directories", 2), "stable").';
m.groups = unique(items(startsWith(items(:, 1), base + "agent-skills/user/skill-groups/"), 2), "stable").';
end

function args = installerServerArgs(storage)
% The "matlab" MCP server arguments recorded in the installer's state.yaml, in the
% form configure writes them: any saved args, then "--extension-file <file>" for each
% extension (paths are relative to the storage folder).
args = strings(1, 0);
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yamlListItems(fileread(stateFile));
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
v = "";
[st, out] = system(sprintf('%s version', q(installer)));
if st ~= 0, return; end
tok = regexp(out, "(v\d+\.\d+\S*)", "tokens", "once");
if ~isempty(tok), v = string(tok{1}); end
end

function latest = latestReleases(repos)
% Latest release tag of each github.com/matlab/<repo> ("" if GitHub cannot be reached).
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

function items = yamlListItems(txt)
% Minimal reader for the installer's state.yaml: every "- value" list item with the
% path of keys above it, as [path, value] (e.g. "a/b/c", "matlab-core").
items = strings(0, 2);
path = strings(1, 0);
depth = zeros(1, 0);
for ln = splitlines(string(txt)).'
    t = strtrim(ln);
    if t == "" || startsWith(t, "#"), continue; end
    ind = strlength(ln) - strlength(strip(ln, "left"));
    keep = depth < ind;
    path = path(keep);
    depth = depth(keep);
    if startsWith(t, "- ")
        items(end+1, :) = [strjoin(path, "/"), strtrim(extractAfter(t, 2))]; %#ok<AGROW>
    elseif contains(t, ":")
        path(end+1) = extractBefore(t, ":"); %#ok<AGROW>
        depth(end+1) = ind; %#ok<AGROW>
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
arch = computer("arch");
plat.isWindows = ispc;
plat.isMac = ismac;
if ispc
    plat.home = string(getenv("USERPROFILE"));
else
    plat.home = string(getenv("HOME"));
end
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

function found = findPreviousInstall(plat, mwSkills)
% Look for a toolkit installation from before the Agentic Toolkit Installer: the
% setupAgenticToolkit installer (agenticToolkitInstaller.mltbx) or the earlier
% agent-driven setup. These are the items MathWorks lists in "Migrate from a
% Previous Installation" (simulink-agentic-toolkit repository). The installer
% refuses to install over them with --non-interactive. Only looks; changes nothing.
% Returns an N-by-2 string array: [what, where].
found = strings(0, 2);
home = plat.home;

% Folders and files the old setups created.
oldFolders = [ ...
    "setupAgenticToolkit install folder",   string(fullfile(home, ".matlab", "agentic-toolkits")); ...
    "Agent-driven setup folder",            string(fullfile(home, ".simulink-agentic-toolkit"))];
for k = 1:size(oldFolders, 1)
    if isfolder(oldFolders(k, 2)), found(end+1, :) = oldFolders(k, :); end %#ok<AGROW>
end
d = dir(fullfile(home, ".local", "bin", "matlab-mcp-core-server*"));
for k = 1:numel(d)
    found(end+1, :) = ["Agent-driven setup MCP server", string(fullfile(d(k).folder, d(k).name))]; %#ok<AGROW>
end

% Add-ons from the old setup. (The current installer's toolbox is called
% "MATLAB MCP Server Toolbox", so it does not match.)
try
    addons = matlab.addons.installedAddons;
    old = ["MathWorks Agentic Toolkit Setup", "MATLAB MCP Core Server Toolbox"];
    for name = reshape(intersect(old, string(addons.Name)), 1, [])
        found(end+1, :) = ["MATLAB add-on", name]; %#ok<AGROW>
    end
catch
    % add-on list not available: skip this check
end

% In the agents' skills folders: links that point into an old installation (one
% outside call per folder), and unmarked copies of MathWorks skills, which the
% installer's configure refuses to replace ("not managed by MathWorks").
for skills = oldSkillFolders(home)
    if ~isfolder(skills), continue; end
    links = listLinks(skills);
    old = links(isOldInstallPath(links(:, 2)), :);
    if ~isempty(old)
        found(end+1, :) = [sprintf("%d skill link(s) to the old install", size(old, 1)), string(skills)]; %#ok<AGROW>
    end
    copies = unmarkedSkillCopies(skills, mwSkills, links(:, 1));
    if ~isempty(copies)
        found(end+1, :) = [sprintf("%d unmarked copy(s) of MathWorks skills", numel(copies)), string(skills)]; %#ok<AGROW>
    end
end

% Agent MCP configurations that still start the old MCP server.
for f = agentMcpFiles(plat)
    if isfile(f) && isOldInstallPath(replace(fileread(f), "\\", "\"))
        found(end+1, :) = ["MCP server entry for the old install", f]; %#ok<AGROW>
    end
end
end

function files = agentMcpFiles(plat)
% The agents' user-level MCP configuration files.
home = plat.home;
files = string(fullfile(home, [".claude.json", ".cursor/mcp.json", ".copilot/mcp-config.json", ...
    ".codex/config.toml", ".gemini/settings.json"]));
if plat.isMac
    files(end+1) = fullfile(home, "Library", "Application Support", "Code", "User", "mcp.json");
elseif plat.isWindows
    files(end+1) = fullfile(getenv("APPDATA"), "Code", "User", "mcp.json");
else
    files(end+1) = fullfile(home, ".config", "Code", "User", "mcp.json");
end
end

function folders = oldSkillFolders(home)
% The agents' user-level skills folders that older setups put MATLAB skills in.
% (Cursor's folder is handled by registerMatlabSkills, with ReplaceSkillCopies.)
folders = string(fullfile(home, [".agents", ".claude", ".codex", ".copilot"], "skills"));
end

function names = mathworksSkillNames(plat, storage)
% Names of the MathWorks skills: every folder holding a SKILL.md in the installed
% toolkits and in the old installation folders.
roots = string(fullfile(plat.home, [".matlab/agentic-toolkits", ".simulink-agentic-toolkit"]));
if storage ~= "", roots = [string(fullfile(storage, "toolkits")), roots]; end
names = strings(1, 0);
for r = roots
    if ~isfolder(r), continue; end
    files = dir(fullfile(r, "**", "SKILL.md"));
    for k = 1:numel(files)
        [~, nm] = fileparts(files(k).folder);
        names(end+1) = string(nm); %#ok<AGROW>
    end
end
names = unique(names);
end

function copies = unmarkedSkillCopies(folder, mwSkills, linkPaths)
% Skill folders in folder that have a MathWorks skill's name but no
% .mathworks-managed marker and are not links: copies made by hand or by an older
% setup. The installer will not replace them.
copies = strings(1, 0);
if isempty(mwSkills) || ~isfolder(folder), return; end
[~, linkNames, linkExt] = fileparts(linkPaths);
linkNames = string(linkNames) + string(linkExt);
for d = dir(folder).'
    if d.isdir && ~startsWith(d.name, ".") && any(mwSkills == d.name) && ~any(linkNames == d.name) ...
            && ~isfile(fullfile(folder, d.name, ".mathworks-managed"))
        copies(end+1) = string(d.name); %#ok<AGROW>
    end
end
end

function remaining = removePreviousInstall(plat, mwSkills)
% Remove a toolkit installation from before the Agentic Toolkit Installer, the way
% the manual-install guide does it from MATLAB: setupAgenticToolkit("uninstall"),
% the old add-ons, the old install folder, the old MCP server, and the agents' MCP
% entries that start it, the agent-driven setup's folder, skill links into the old
% folders, and unmarked copies of MathWorks skills (moved to skills-backup, not
% deleted). Each part is tried on its own; a failure is reported and the rest goes
% on. Returns what findPreviousInstall still finds afterwards.
printInfo("Removing the previous installation ...");
home = plat.home;

% 1. The earlier installer's own uninstall.
if exist("setupAgenticToolkit", "file")
    try
        setupAgenticToolkit("uninstall");
        printOK("Ran setupAgenticToolkit(""uninstall"").");
    catch err
        printWarn("setupAgenticToolkit(""uninstall"") failed: " + err.message);
    end
end

% 2. The old add-ons. (The current installer's toolbox is "MATLAB MCP Server
%    Toolbox", which is not touched.)
try
    addons = matlab.addons.installedAddons;
    for name = ["MathWorks Agentic Toolkit Setup", "MATLAB MCP Core Server Toolbox"]
        for id = reshape(unique(string(addons.Identifier(string(addons.Name) == name))), 1, [])
            try
                matlab.addons.uninstall(id, "All", true);
                printOK("Uninstalled add-on: " + name);
            catch err
                printWarn("Could not uninstall add-on " + name + ": " + err.message);
            end
        end
    end
catch err
    printWarn("Could not list the MATLAB add-ons: " + err.message);
end

% 3. The earlier installer's folder.
oldFolder = fullfile(home, ".matlab", "agentic-toolkits");
if isfolder(oldFolder)
    [ok, msg] = rmdir(oldFolder, "s");
    if ok, printOK("Deleted " + oldFolder); else, printWarn("Could not delete " + oldFolder + ": " + msg); end
end

% 4. The old MCP server (agent-driven setup) and the agents' entries that start it.
d = dir(fullfile(home, ".local", "bin", "matlab-mcp-core-server*"));
for k = 1:numel(d)
    f = fullfile(d(k).folder, d(k).name);
    try
        delete(f);
        printOK("Deleted the old MCP server: " + f);
    catch err
        printWarn("Could not delete " + f + ": " + err.message);
    end
end
for f = agentMcpFiles(plat)
    if ~isfile(f), continue; end
    [names, msg] = removeOldMcpEntries(f);
    if msg ~= ""
        printWarn(msg);
    elseif ~isempty(names)
        printOK("Removed old MCP server entr" + ternary(isscalar(names), "y ", "ies ") + ...
            strjoin("""" + names + """", ", ") + " from " + f);
    end
end

% 5. Skill links into the old folders, and unmarked copies of MathWorks skills.
stamp = string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
for skills = oldSkillFolders(home)
    if ~isfolder(skills), continue; end
    links = listLinks(skills);
    old = links(isOldInstallPath(links(:, 2)), 1);
    for k = 1:numel(old)
        removeLink(old(k));
    end
    left = listLinks(skills);
    nLeft = sum(ismember(old, left(:, 1)));
    if numel(old) > nLeft
        printOK(sprintf("Removed %d skill link(s) to the old install from %s", numel(old) - nLeft, skills));
    end
    if nLeft > 0
        printWarn(sprintf("Could not remove %d skill link(s) in %s", nLeft, skills));
    end
    copies = unmarkedSkillCopies(skills, mwSkills, left(:, 1));
    if isempty(copies), continue; end
    backup = fullfile(fileparts(skills), "skills-backup", stamp);
    moved = 0;
    for c = copies
        if ~isfolder(backup), mkdir(backup); end
        [ok, msg] = movefile(fullfile(skills, c), fullfile(backup, c));
        if ok, moved = moved + 1; else, printWarn("Could not move " + fullfile(skills, c) + ": " + msg); end
    end
    if moved > 0
        printOK(sprintf("Moved %d unmarked copy(s) of MathWorks skills from %s to %s", moved, skills, backup));
    end
end

% 6. The agent-driven setup's folder (after the links into it are gone).
oldFolder = fullfile(home, ".simulink-agentic-toolkit");
if isfolder(oldFolder)
    [ok, msg] = rmdir(oldFolder, "s");
    if ok, printOK("Deleted " + oldFolder); else, printWarn("Could not delete " + oldFolder + ": " + msg); end
end

remaining = findPreviousInstall(plat, mwSkills);
if isempty(remaining)
    printOK("Previous installation removed.");
else
    printWarn("Still found from the previous installation (the installer may stop in step 4 because of it):");
    for k = 1:size(remaining, 1)
        fprintf("      - %-38s %s\n", remaining(k, 1), remaining(k, 2));
    end
end
fprintf("\n");
end

function [removed, msg] = removeOldMcpEntries(file)
% Remove, from one agent MCP configuration file, every server entry that starts the
% old MCP server (paths matched by isOldInstallPath). Other entries and the rest
% of the file are kept as they are; a backup is saved first. JSON files: entries
% under any "mcpServers" or "servers" object, also nested (for example the
% per-project entries in ~/.claude.json). TOML (Codex): [mcp_servers.<name>]
% tables, with their sub-tables. Returns the names removed, and a message when the
% file could not be changed safely.
removed = strings(1, 0);
msg = "";
raw = string(fileread(file));
if ~isOldInstallPath(replace(raw, "\\", "\")), return; end
if endsWith(lower(file), ".toml")
    [newText, removed] = removeTomlServers(raw);
else
    try
        jsondecode(raw);
    catch
        msg = file + " is not valid JSON, so its old MCP entries were not removed.";
        return
    end
    c = char(raw);
    top = find(c == '{', 1);
    spans = zeros(0, 2);
    [spans, removed] = oldServerSpans(c, top, spans, removed, 0);
    [~, order] = sort(spans(:, 1), "descend");
    for k = reshape(order, 1, [])
        c = deleteMember(c, spans(k, 1), spans(k, 2));
    end
    newText = string(c);
    try
        jsondecode(newText);
    catch
        removed = strings(1, 0);
        msg = "Could not remove the old MCP entries from " + file + " safely, so it was left as it is.";
        return
    end
end
if isempty(removed), return; end
copyfile(file, file + ".bak_" + string(datetime("now", "Format", "yyyyMMdd_HHmmss")));
writeText(file, newText);
end

function [spans, names] = oldServerSpans(c, objStart, spans, names, level)
% Walk the JSON object at objStart (a few levels deep) and collect the members of
% "mcpServers" / "servers" objects whose entry names an old-install path.
if level > 4, return; end
[keys, members] = objectMembers(c, objStart);
for k = 1:numel(keys)
    if any(keys(k) == ["mcpServers", "servers"])
        [sKeys, sMembers] = objectMembers(c, members(k, 2));
        for j = 1:numel(sKeys)
            body = string(c(sMembers(j, 2):sMembers(j, 3)));
            if isOldInstallPath(replace(body, "\\", "\"))
                spans(end+1, :) = [sMembers(j, 1), sMembers(j, 3)]; %#ok<AGROW>
                names(end+1) = sKeys(j); %#ok<AGROW>
            end
        end
    else
        [spans, names] = oldServerSpans(c, members(k, 2), spans, names, level + 1);
    end
end
end

function [keys, members] = objectMembers(c, objStart)
% Members of the JSON object that starts at objStart whose values are objects:
% their names, and [key start, value {, value }] positions.
keys = strings(1, 0);
members = zeros(0, 3);
n = numel(c);
j = objStart + 1;
depth = 0;
while j <= n
    ch = c(j);
    if ch == '"'
        k = j + 1;
        while k <= n && c(k) ~= '"'
            if c(k) == '\', k = k + 1; end
            k = k + 1;
        end
        if depth == 0
            m = k + 1;
            while m <= n && isspace(c(m)), m = m + 1; end
            if m <= n && c(m) == ':'
                m = m + 1;
                while m <= n && isspace(c(m)), m = m + 1; end
                if m <= n && c(m) == '{'
                    e = matchingBrace(c, m);
                    keys(end+1) = string(c(j+1:k-1)); %#ok<AGROW>
                    members(end+1, :) = [j, m, e]; %#ok<AGROW>
                    j = e + 1;
                    continue
                end
            end
        end
        j = k + 1;
        continue
    elseif ch == '{' || ch == '['
        depth = depth + 1;
    elseif ch == '}' || ch == ']'
        if depth == 0, return; end
        depth = depth - 1;
    end
    j = j + 1;
end
end

function c = deleteMember(c, s, e)
% Delete the object member c(s:e) ("name": {...}) and the comma that separates it
% from its neighbour, keeping the layout of the rest.
p = s - 1;
while p >= 1 && isspace(c(p)), p = p - 1; end      % c(p) is "{" or ","
a = e + 1;
while a <= numel(c) && isspace(c(a)), a = a + 1; end
if a <= numel(c) && c(a) == ','                      % not the last member
    c(p+1:a) = [];
elseif c(p) == ','                                    % last member: drop the comma before it
    c(p:e) = [];
else                                                  % the only member
    c(p+1:e) = [];
end
end

function [txt, removed] = removeTomlServers(txt)
% Remove [mcp_servers.<name>] tables (and [mcp_servers.<name>.*] sub-tables) whose
% lines name an old-install path.
removed = strings(1, 0);
lines = splitlines(txt);
header = regexp(lines, '^\s*\[\s*mcp_servers\.("[^"]+"|[A-Za-z0-9_-]+)', "tokens", "once");
isTable = ~cellfun(@isempty, regexp(lines, '^\s*\[', "once"));
owner = strings(size(lines));                    % server each line belongs to
cur = "";
for k = 1:numel(lines)
    if isTable(k)
        if isempty(header{k}), cur = ""; else, cur = erase(string(header{k}{1}), """"); end
    end
    owner(k) = cur;
end
for name = unique(owner(owner ~= "")).'
    rows = owner == name;
    if any(isOldInstallPath(replace(lines(rows), "\\", "\")))
        lines(rows) = missing;
        removed(end+1) = name; %#ok<AGROW>
    end
end
txt = join(lines(~ismissing(lines)), newline);
end

function tf = isOldInstallPath(txt)
% True where the text names a path from the old setups.
txt = lower(replace(string(txt), "\", "/"));
tf = contains(txt, ["/.matlab/agentic-toolkits", "/.simulink-agentic-toolkit", "matlab-mcp-core-server"]);
end

function [links, ok] = listLinks(folder)
% [path, target] of every link (symlink or junction, even a broken one) directly
% in folder, from ONE outside call. ok is false when the call itself failed.
links = strings(0, 2);
if ~isfolder(folder), ok = true; return; end
if ispc
    lit = replace(string(folder), "'", "''");
    cmd = "powershell -NoProfile -NonInteractive -Command ""Get-ChildItem -LiteralPath '" + lit + ...
        "' -Force -ErrorAction SilentlyContinue | Where-Object { $_.LinkType } | ForEach-Object { $_.FullName + [char]9 + ($_.Target -join ';') }""";
else
    % macOS / Linux: ask Java directly (no shell: zsh fails on globs that match nothing).
    ok = true;
    try
        files = java.io.File(char(folder)).listFiles();
        for k = 1:numel(files)
            jp = files(k).toPath();
            if java.nio.file.Files.isSymbolicLink(jp)
                links(end+1, :) = [string(files(k).getPath()), ...
                    string(java.nio.file.Files.readSymbolicLink(jp).toString())]; %#ok<AGROW>
            end
        end
    catch
        ok = false;
    end
    return
end
[st, out] = system(char(cmd));
ok = st == 0;
if ~ok, return; end
for ln = splitlines(strtrim(string(out))).'
    parts = split(ln, char(9));
    if numel(parts) == 2
        t = extractBefore(parts(2) + ";", ";");              % first target only
        t = regexprep(t, "^\\\\\?\?\\", "");                % junctions: drop the \??\ prefix
        links(end+1, :) = [parts(1), t]; %#ok<AGROW>
    end
end
end

function reportPreviousInstall(found)
% Step 1: say what was found and what it means for the install in step 4.
if isempty(found)
    printOK("No previous installation (setupAgenticToolkit or agent-driven setup) found.");
    return
end
printWarn("Found a previous installation of the toolkits (setupAgenticToolkit or the earlier agent-driven setup):");
for k = 1:size(found, 1)
    fprintf("      - %-38s %s\n", found(k, 1), found(k, 2));
end
printInfo("It must be removed before the toolkits are installed. After you confirm, setup removes");
printInfo("it: the old add-ons, the old folders, the old MCP server and its agent entries, and old");
printInfo("skill links. Unmarked copies of MathWorks skills are moved to skills-backup, not deleted.");
fprintf("\n");
end

function printPreviousInstallHelp(installer, mlRoot, plat, mode, opts)
% Step 4 stopped: the installer will not remove a previous installation unattended.
cmd = q(installer) + " install --skip-configure --matlab-root=" + q(mlRoot);
if opts.DisableTelemetry, cmd = cmd + " --disable-telemetry"; end
if plat.isWindows
    terminal = "PowerShell";
    cmd = "& " + cmd;
elseif plat.isMac
    terminal = "Terminal";
else
    terminal = "a terminal";
end
rerun = "setupMatlabAgents(" + ternary(mode == "Cursor", """Cursor"", ", "") + "SkipInstall=true";
if mlRoot ~= string(matlabroot), rerun = rerun + ", MatlabRoot=""" + mlRoot + """"; end
rerun = rerun + ")";
guide = "https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md";

fprintf("\n");
printWarn("The installer still finds a previous installation of the toolkits on this computer.");
fprintf(['\n' ...
    '  The newer MathWorks Agentic Toolkit Installer (v0.4.0, released 19 November 2026,\n' ...
    '  and later) requires older installations, made with setupAgenticToolkit or the\n' ...
    '  earlier agent-driven setup, to be deleted before it installs the toolkits. Setup\n' ...
    '  removed what it could in step 1, but the installer still finds something. The\n' ...
    '  installer deletes the rest for you, but only as part of a manual install, where\n' ...
    '  you confirm the removal. It cannot do this when it is started from MATLAB.\n\n' ...
    '  To finish the install:\n\n' ...
    '    1. Close your coding agents (Cursor, Claude Code, and any others).\n\n' ...
    '    2. Open %s and run this command:\n\n' ...
    '         %s\n\n' ...
    '    3. When the installer asks to remove the previous installation, confirm.\n\n' ...
    '    4. Back in MATLAB, finish the setup:\n\n' ...
    '         %s\n\n' ...
    '  For what the installer removes, and what you still need to clean up yourself, see:\n' ...
    '  <a href="matlab:web(''%s'',''-browser'')">Migrate from a Previous Installation</a>\n\n'], ...
    terminal, cmd, rerun, guide);
end

function checkStartupFile(fix)
% Find startup.m files outside matlabroot and offer to disable old SATK lines in them.
files = which("startup.m", "-all");
if ischar(files), files = {files}; end
files = files(~startsWith(files, matlabroot));
if isempty(files)
    printOK("No user startup.m: no old setup lines to clean up.");
    return
end
pattern = "satk_initialize|addpath\(.*(agentic|simulink-agentic-toolkit|matlab-agentic-toolkit)";
for k = 1:numel(files)
    f = files{k};
    lines = readlines(f);
    hit = ~startsWith(strtrim(lines), "%") & ~cellfun(@isempty, regexp(lines, pattern, "once"));
    if ~any(hit)
        printOK("startup.m has no old setup lines: " + f);
        continue
    end
    printWarn(sprintf("Found %d line(s) from an old manual setup in %s:", nnz(hit), f));
    fprintf("      %s\n", lines(hit));
    if ~fix
        printInfo("FixStartup = false: remove these lines yourself before using the toolkits.");
        continue
    end
    question = sprintf("Comment out the %d old setup line(s) in %s? A backup is saved first.", nnz(hit), f);
    if askChoice("Old setup lines in startup.m", question, ["Yes", "No"], "Yes") ~= "Yes"
        printInfo("Left as they are: remove these lines yourself before using the toolkits.");
        continue
    end
    bak = f + ".bak_" + string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
    copyfile(f, bak);
    lines(hit) = "% [disabled by setupMatlabAgents] " + lines(hit);
    writelines(lines, f);
    printOK("Commented them out. Backup: " + bak);
end
end
%% ======================================================================
%% Cursor
%% ======================================================================

function app = findCursor()
% Where Cursor is installed ("" if not found): the app, or else its "cursor" command.
app = "";
if ismac
    for c = ["/Applications/Cursor.app", string(fullfile(getenv("HOME"), "Applications", "Cursor.app"))]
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

function exe = findOnPath(name)
% First match for a command on the system PATH ("" if none).
if ispc
    [st, out] = system("where " + name + " 2>nul");
else
    [st, out] = system("command -v " + name + " 2>/dev/null");
end
exe = "";
if st == 0 && strtrim(string(out)) ~= ""
    lines = splitlines(strtrim(string(out)));
    exe = lines(1);
end
end

function [result, msg] = configureCursorMcp(mcpFile, server, serverArgs)
% Add or update the "matlab" entry under "mcpServers" in Cursor's mcp.json.
% Only that entry is changed: the rest of the file is kept as it is, and a backup
% is saved first. Returns "already", "added", "updated" or "failed".
msg = "";
entry = mcpEntryText(server, serverArgs);
if ~isfile(mcpFile)
    folder = fileparts(mcpFile);
    if ~isfolder(folder), mkdir(folder); end
    writeText(mcpFile, "{" + newline + "  ""mcpServers"": {" + newline + "    ""matlab"": " + ...
        indentText(entry, "    ") + newline + "  }" + newline + "}" + newline);
    result = "added";
    return
end
raw = string(fileread(mcpFile));
try
    cfg = jsondecode(raw);
catch
    result = "failed";
    msg = mcpFile + " is not valid JSON, so setup did not change it.";
    return
end
if isstruct(cfg) && isfield(cfg, "mcpServers") && isstruct(cfg.mcpServers) && isfield(cfg.mcpServers, "matlab")
    e = cfg.mcpServers.matlab;
    if isfield(e, "command") && samePath(e.command, server) && isfield(e, "args") ...
            && isequal(string(e.args(:)).', serverArgs)
        result = "already";
        return
    end
end
c = char(raw);
top = find(c == '{', 1);
if isempty(top) || ~isstruct(cfg)
    result = "failed";
    msg = mcpFile + " does not hold a JSON object, so setup did not change it.";
    return
end
[s, e] = keyObject(c, top, "mcpServers");
if s == 0                                      % no "mcpServers" yet: add it first
    body = strtrim(c(top+1:matchingBrace(c, top)-1));
    insert = newline + "  ""mcpServers"": {" + newline + "    ""matlab"": " + indentText(entry, "    ") + ...
        newline + "  }" + ternary(isempty(body), newline, ",");
    newText = string(c(1:top)) + insert + string(c(top+1:end));
    result = "added";
else
    [ms, me] = keyObject(c, s, "matlab");
    if ms > 0                                  % replace the old "matlab" entry
        newText = string(c(1:ms-1)) + indentText(entry, "    ") + string(c(me+1:end));
        result = "updated";
    else                                       % add "matlab" next to the other servers
        body = strtrim(c(s+1:e-1));
        insert = newline + "    ""matlab"": " + indentText(entry, "    ") + ternary(isempty(body), newline + "  ", ",");
        newText = string(c(1:s)) + insert + string(c(s+1:end));
        result = "added";
    end
end
try
    jsondecode(newText);
catch
    result = "failed";
    msg = "Could not update " + mcpFile + " safely, so it was left as it is.";
    return
end
backup = mcpFile + ".bak_" + string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
copyfile(mcpFile, backup);
writeText(mcpFile, newText);
msg = " Backup: " + backup;
end

function txt = mcpEntryText(server, serverArgs)
% The "matlab" server entry as pretty-printed JSON.
entry = struct("type", "stdio", "command", char(server), "args", {cellstr(serverArgs)});
txt = string(jsonencode(entry, PrettyPrint=true));
end

%% ======================================================================
%% Grok Build CLI
%% ======================================================================

function exe = findGrok()
% Where xAI's Grok Build CLI is installed ("" if not found): its installer puts it
% in ~/.grok/bin; otherwise a "grok" command on the PATH, unless that is the
% unrelated npm package of the same name (a link into node_modules).
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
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

function [result, msg] = configureGrokMcp(file, server, serverArgs)
% The "matlab" entry in Grok Build's ~/.grok/config.toml: a [mcp_servers.matlab]
% table with the same command and arguments as the other agents' entries. Any
% earlier [mcp_servers.matlab] table (and its sub-tables) is replaced; everything
% else in the file is kept, and a backup is saved first.
msg = "";
block = ["[mcp_servers.matlab]"; "command = " + tomlString(server); ...
    "args = [" + strjoin(arrayfun(@tomlString, serverArgs), ", ") + "]"];
old = "";
if isfile(file), old = string(fileread(file)); end
[rest, current] = splitTomlServer(old, "matlab");
if isequal(strip(current(strip(current) ~= "")), block)
    result = "already";
    return
end
result = ternary(isempty(current), "added", "updated");
txt = strip(rest, "right");
if txt ~= "", txt = txt + newline + newline; end
txt = txt + strjoin(block, newline) + newline;
try
    if ~isfolder(fileparts(file)), mkdir(fileparts(file)); end
    if isfile(file)
        bak = file + ".bak_" + string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
        copyfile(file, bak);
        msg = " Backup: " + bak;
    end
    writeText(file, txt);
catch err
    result = "failed";
    msg = "Could not write " + file + ": " + err.message;
end
end

function [rest, table] = splitTomlServer(txt, name)
% Split TOML text into the [mcp_servers.<name>] table with its sub-tables, and
% everything else.
lines = splitlines(string(txt));
cells = cellstr(lines);                    % regexp returns cells even for one line
header = regexp(cells, '^\s*\[\s*mcp_servers\.("[^"]+"|[A-Za-z0-9_-]+)', "tokens", "once");
isTable = ~cellfun(@isempty, regexp(cells, '^\s*\[', "once"));
mine = false(size(lines));
cur = false;
for k = 1:numel(lines)
    if isTable(k)
        cur = ~isempty(header{k}) && erase(string(header{k}{1}), """") == name;
    end
    mine(k) = cur;
end
table = lines(mine);
rest = strjoin(lines(~mine), newline);
end

function s = tomlString(v)
% A TOML string for v: a literal string ('...', no escapes, so Windows paths stay
% as they are) unless v contains a quote, then a basic string with escapes.
v = string(v);
if ~contains(v, "'") && ~contains(v, newline)
    s = "'" + v + "'";
else
    s = """" + replace(replace(v, "\", "\\"), """", "\""") + """";
end
end

function [ok, detail] = checkGrokMcp(file, server)
% Test: config.toml has a [mcp_servers.matlab] table whose command is the installed server.
ok = false;
if ~isfile(file), detail = "no " + file; return; end
[~, table] = splitTomlServer(fileread(file), "matlab");
cmd = regexp(strjoin(table, newline), "^\s*command\s*=\s*['""]([^'""]+)['""]", "tokens", "once", "lineanchors");
if isempty(cmd), detail = "no ""matlab"" entry in " + file; return; end
ok = samePath(string(cmd{1}), server);
detail = ternary(ok, "matlab -> " + string(cmd{1}), "matlab points elsewhere: " + string(cmd{1}));
end

function [ok, detail] = checkCursorMcp(mcpFile, server)
% Test: mcp.json is valid and its "matlab" entry starts the installed server.
ok = false;
if ~isfile(mcpFile), detail = "no " + mcpFile; return; end
try
    cfg = jsondecode(fileread(mcpFile));
    e = cfg.mcpServers.matlab;
catch
    detail = "no valid ""matlab"" entry in " + mcpFile;
    return
end
ok = isfield(e, "command") && samePath(e.command, server);
detail = ternary(ok, "matlab -> " + string(e.command), "matlab points elsewhere: " + string(e.command));
end

function [s, e] = keyObject(c, objStart, key)
% Positions of the { and } of the object value of "key", directly inside the
% object that starts at objStart (0, 0 if there is none).
s = 0; e = 0;
n = numel(c);
j = objStart + 1;
depth = 0;
while j <= n
    ch = c(j);
    if ch == '"'
        k = j + 1;
        while k <= n && c(k) ~= '"'
            if c(k) == '\', k = k + 1; end
            k = k + 1;
        end
        name = c(j+1:k-1);
        j = k + 1;
        if depth == 0 && strcmp(name, key)
            m = j;
            while m <= n && isspace(c(m)), m = m + 1; end
            if m <= n && c(m) == ':'
                m = m + 1;
                while m <= n && isspace(c(m)), m = m + 1; end
                if m <= n && c(m) == '{'
                    s = m;
                    e = matchingBrace(c, m);
                    return
                end
            end
        end
        continue
    elseif ch == '{' || ch == '['
        depth = depth + 1;
    elseif ch == '}' || ch == ']'
        if depth == 0, return; end
        depth = depth - 1;
    end
    j = j + 1;
end
end

function k = matchingBrace(c, i)
% Index of the bracket that closes the one at i, skipping text inside strings.
depth = 0; inString = false; escaped = false;
for j = i:numel(c)
    ch = c(j);
    if inString
        if escaped
            escaped = false;
        elseif ch == '\'
            escaped = true;
        elseif ch == '"'
            inString = false;
        end
    elseif ch == '"'
        inString = true;
    elseif ch == '{' || ch == '['
        depth = depth + 1;
    elseif ch == '}' || ch == ']'
        depth = depth - 1;
        if depth == 0, k = j; return; end
    end
end
k = 0;
end

function s = indentText(txt, pad)
s = replace(string(txt), newline, newline + pad);
end

function writeText(file, txt)
fid = fopen(file, "w", "n", "UTF-8");
if fid < 0, error("setupMatlabAgents:write", "Cannot write %s", file); end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, "%s", txt);
end

function exe = findClaudeCli(plat)
% Locate the Claude Code CLI (used only to tell whether Claude Code is installed).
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

function answer = askChoice(title, question, choices, default)
% One question with 2 or 3 buttons: a dialog in the desktop, otherwise a prompt in
% the Command Window. Closing the dialog returns "".
if usejava("desktop")
    buttons = cellstr(choices);
    answer = string(questdlg(char(question), char(title), buttons{:}, char(default)));
else
    typed = strtrim(string(input(sprintf("  %s [%s, default %s]: ", replace(question, newline, " "), ...
        strjoin(choices, "/"), default), "s")));
    answer = default;
    if typed ~= ""
        hit = choices(startsWith(lower(choices), lower(typed)));
        answer = ternary(isempty(hit), "", hit(1));
    end
end
fprintf("  [ ?? ] %s -> %s\n", replace(question, newline, " "), ternary(answer == "", "(closed)", answer));
end

%% ======================================================================
%% Paths, and links made by older versions of these scripts
%% ======================================================================

function n = cleanUpOldSetup(folders, toolkitsRoot)
% Remove what older versions of these scripts made: links that point into a
% toolkit's skills-catalog, and copies marked .copied-by-setup. Never deletes
% through a link and never touches anything else. (registerMatlabSkills does the
% same; setup runs it before the installer so nothing is in the installer's way.)
n = 0;
for f = folders
    if ~isfolder(f), continue; end
    nHere = 0;
    [links, ok] = listLinks(f);
    if ~ok
        printWarn("Could not list the links in " + f + ": old links there were not checked.");
    end
    linkNames = strings(1, 0);
    for k = 1:size(links, 1)
        [~, nm, ext] = fileparts(links(k, 1));
        linkNames(end+1) = nm + ext; %#ok<AGROW>
        if isOurLink(links(k, 1), links(k, 2), toolkitsRoot)
            removeLink(links(k, 1));
            nHere = nHere + 1;
        end
    end
    for d = dir(f).'
        if d.isdir && ~startsWith(d.name, ".") && ~any(strcmpi(linkNames, d.name)) && ...
                isfile(fullfile(f, d.name, ".copied-by-setup"))
            rmdir(fullfile(f, d.name), "s");
            nHere = nHere + 1;
        end
    end
    if nHere > 0
        printInfo(sprintf("Removed %d skill link%s made by an earlier version of this setup from %s.", ...
            nHere, ternary(nHere == 1, "", "s"), f));
    end
    n = n + nHere;
end
end

function tf = isOurLink(p, target, toolkitsRoot)
% A link made by these scripts: it points into a toolkit's skills-catalog.
t = tidyPath(target);
tf = contains(t, "skills-catalog") && ...
    (startsWith(t, tidyPath(toolkitsRoot), "IgnoreCase", ispc) || ~isfolder(p));
end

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

function tf = samePath(a, b)
% Compare two paths: same text after tidying, or the same real location.
a = tidyPath(a); b = tidyPath(b);
if a == "" || b == "", tf = false; return; end
if ispc, tf = strcmpi(a, b); else, tf = a == b; end
if ~tf
    try
        ca = string(java.io.File(a).getCanonicalPath());
        cb = string(java.io.File(b).getCanonicalPath());
        if ispc, tf = strcmpi(ca, cb); else, tf = ca == cb; end
    catch
        % no Java: keep the text comparison
    end
end
end

function p = tidyPath(p)
p = strtrim(string(p));
if ispc, p = replace(p, "/", "\"); end
p = regexprep(p, "(?<=.)[\\/]+$", "");    % no trailing separator (keeps a bare root)
end

function removeLink(p)
% Removes only the link itself, never the files it points to.
if ispc
    [~, ~] = system(sprintf('rmdir %s', q(p)));
else
    [~, ~] = system(sprintf('rm %s', q(p)));
end
end

%% ======================================================================
%% Small helpers
%% ======================================================================

function row = testRow(ok, name, detail)
row = [ternary(ok, "PASS", "FAIL"), string(name), string(detail)];
end

function s = q(p)
% Double-quote a path for the shell.
s = """" + string(p) + """";
end

function s = indent(txt)
s = strjoin("    " + splitlines(strtrim(string(txt))), newline);
end

function out = ternary(c, a, b)
if c, out = a; else, out = b; end
end

function printBanner(title)
line = repmat('=', 1, 78);
fprintf("\n%s\n  %s\n  %s\n%s\n", line, title, char(datetime("now")), line);
end

function printStep(n, title)
fprintf("\n---- Step %d: %s %s\n", n, title, repmat('-', 1, max(3, 62 - strlength(title))));
end

function printKV(k, v)
fprintf("  %-22s %s\n", k + ":", v);
end

function printOK(msg),   fprintf("  [ OK ] %s\n", msg); end
function printInfo(msg), fprintf("  [ .. ] %s\n", msg); end
function printWarn(msg), fprintf(2, "  [WARN] %s\n", msg); end

%% ======================================================================
%% Claude Code MCP helpers
%% ======================================================================

function reg = mcpRegistration(claudeExe)
% Parse "claude mcp get matlab": scope, status, command and arguments.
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

function out = stripTerminalCodes(out)
% Run from MATLAB, the Claude CLI may format its output for a terminal: cursor
% moves ("ESC[<n>G") instead of spaces, plus colour and cursor codes. Turn the
% moves back into spaces and drop the rest.
out = regexprep(string(out), "\x1B\[\d*G", " ");
out = regexprep(out, "\x1B(\[[0-9;?]*[A-Za-z]|[78()][A-Za-z0-9]?)", "");
out = replace(out, char(13), "");
end

function v = outputField(out, name)
% Value of a "  Name: value" line ("" if there is none).
tok = regexp(out, "\n\s*" + name + ":[ \t]*([^\r\n]*)", "tokens", "once");
if isempty(tok), v = ""; else, v = strtrim(string(tok{1})); end
end
