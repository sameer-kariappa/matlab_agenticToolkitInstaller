function setupInfo = setupMatlabAgents(agents, opts)
%SETUPMATLABAGENTS  Install or update the MATLAB & Simulink Agentic Toolkits for your coding agents.
%
%   setupMatlabAgents("Cursor")                 % Cursor
%   setupMatlabAgents("Claude")                 % Claude Code
%   setupMatlabAgents(["Cursor", "Claude"])     % both
%   setupMatlabAgents(agents, Name=Value, ...)
%   info = setupMatlabAgents(...)
%
%   Say which agents to set up: there is no default. Run it the first time, and
%   again whenever you want the latest toolkits. Updates follow MathWorks'
%   recommended path (agentic-toolkit-installer README, "Update the Installer and
%   Toolkits"): download the installer again and rerun "install --skip-configure".
%   The toolkits are replaced in place; nothing is uninstalled.
%
%     Step 1  Existing toolkits: show installed vs latest versions and what will be
%             replaced, then ask once: Install/Update or Cancel. Also looks for a
%             previous installation (setupAgenticToolkit or the earlier
%             agent-driven setup), which the installer must remove first, and
%             checks startup.m for lines from an old manual SATK setup.
%     Step 2  System: MATLAB version, Simulink (version, licence), OS and version,
%             and which of the chosen agents are installed.
%     Step 3  Download the latest Agentic Toolkit Installer for this OS.
%     Step 4  Install / update the toolkits:
%             "install --non-interactive --skip-configure", then a Before -> After table.
%             The installer will not remove a previous installation when it runs
%             non-interactively. If it stops for that reason, setup explains why and
%             gives the command to run once in a terminal, then how to finish.
%     Step 5  Set up each chosen agent's MATLAB MCP server:
%               Cursor  the "matlab" entry in ~/.cursor/mcp.json (other servers are
%                       kept; a backup is saved first)
%               Claude  "claude mcp add --scope user matlab ..." (left as it is when
%                       already right, or when the MathWorks installer manages it)
%     Step 6  Link the core skill groups (matlab-core, and model-based-design-core
%             when Simulink is installed) into ~/.agents/skills, the cross-agent
%             folder, and also into ~/.claude/skills when Claude is chosen (Claude
%             Code does not read .agents). If Cursor and Claude Code or Codex are
%             both installed, a note says the skills might appear twice.
%     Step 7  Run tests: local checks of the files, links and each agent's MCP setup.
%     Then    A summary, and an offer to run REGISTERMATLABSKILLS (choose and link
%             more skill groups).
%
%   Links are symlinks on macOS/Linux and directory junctions on Windows (no admin
%   rights or Developer Mode needed). If a link cannot be made, the skill is copied
%   instead and refreshed the next time setup runs. Skill folders the MathWorks
%   installer manages (they contain .mathworks-managed) are left to it.
%
%   The paths found here are saved with SETPREF (group "MatlabAgenticToolkits")
%   so that CHOOSEMATLABSKILLS and REGISTERMATLABSKILLS can find
%   the toolkits later.
%
%   Name-Value options:
%     MatlabRoot          MATLAB installation the MCP server should start.
%                         Default: matlabroot (on macOS this is the .app bundle).
%     InstallerPath       Use an installer you already downloaded instead of
%                         downloading the latest release. Default: "" (download).
%     SkipInstall         true = do not run "install" (only re-check the agents, the
%                         skills and the tests). Default: false.
%     ReplaceSkillCopies  true = if a skills folder holds a copy of a core skill made
%                         by something else, move it to <folder>-backup/<time>/ and
%                         link instead. false = leave such copies. Default: true.
%     FixStartup          true = offer to comment out old SATK lines in startup.m.
%                         false = only report them. Default: true.
%     DisableTelemetry    Pass --disable-telemetry to the installer. Default: false.
%     AskRegisterSkills   true = at the end, ask whether to run registerMatlabSkills.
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

plat = detectPlatform();
agents = checkAgents(agents, plat);
useClaude = any(agents == "Claude");
useCursor = any(agents == "Cursor");
agentText = strjoin(replace(agents, "Claude", "Claude Code"), " and ");

t0 = tic;
printBanner("MATLAB & Simulink Agentic Toolkits -> " + agentText + " (install or update)");
setupDir = fullfile(plat.home, ".matlab-agentic-setup");
summary = strings(0, 2);               % [step, result] for the final table
if nargout > 0, setupInfo = struct(); end
skillDirs = ".agents";                 % core skills go into ~/<dir>/skills for each of these
if useClaude, skillDirs(end+1) = ".claude"; end

components = struct( ...
    "name", {"MATLAB Agentic Toolkit", "Simulink Agentic Toolkit", "MATLAB MCP Server", "Agentic Toolkit Installer"}, ...
    "repo", {"matlab-agentic-toolkit", "simulink-agentic-toolkit", "matlab-mcp-server", "agentic-toolkit-installer"});

%% ---------------------------------------------------------------- Step 1
printStep(1, "Existing toolkits");
printKV("Agents to set up", agentText);
before = readInstalled(plat, setupDir, opts.InstallerPath);
printKV("Installed in", ternary(before.storage == "", "(nothing installed yet)", before.storage));
managed = installerManaged(before.storage);
reportManaged(managed, useClaude);
previous = findPreviousInstall(plat);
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
if askChoice("Install or update", question, ["Install/Update", "Cancel"], "Install/Update") ~= "Install/Update"
    printWarn("Cancelled: nothing was changed.");
    return
end
fprintf("\n");
checkStartupFile(opts.FixStartup);
summary(end+1, :) = ["1 Existing toolkits", ternary(before.storage == "", "first install", ...
    sprintf("%d to install or replace", nChanges)) + ternary(isempty(previous), "", ", previous installation found")];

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
if isempty(simVer)
    printKV("Simulink", "not installed (MATLAB-only setup)");
else
    printKV("Simulink", "version " + simVer(1).Version + ternary(hasSimulink, ", licensed", ", no licence available"));
end
printKV("Home folder", plat.home);
claudeExe = "";
cursorApp = "";
if useCursor
    cursorApp = findCursor();
    printKV("Cursor", ternary(cursorApp == "", "not found (https://cursor.com)", cursorApp));
end
if useClaude
    claudeExe = findClaudeCli(plat);
    printKV("Claude Code", ternary(claudeExe == "", "not found (https://claude.com/claude-code)", claudeExe));
end

if ~isfolder(mlRoot)
    error("setupMatlabAgents:badRoot", "MatlabRoot does not exist: %s", mlRoot);
end
printOK("System checked.");
summary(end+1, :) = ["2 System", "R" + rel + ternary(hasSimulink, " + Simulink", " (no Simulink)") + ", " + plat.label];

%% ---------------------------------------------------------------- Step 3
printStep(3, "Download the agentic installer");
if ~isfolder(setupDir), mkdir(setupDir); end
installer = char(opts.InstallerPath);
if installer == ""
    installer = fullfile(setupDir, plat.exeName);
    url = "https://github.com/matlab/agentic-toolkit-installer/releases/latest/download/" + plat.asset;
    printInfo("Downloading " + url);
    printInfo("        to  " + installer);
    websave(installer, url, weboptions("Timeout", 180));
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
    % The installer refuses to update its skill copies if our links are in the way.
    for dirName = skillDirs
        n = handBackToInstaller(managedFor(managed, dirName), fullfile(before.storage, "toolkits"), ...
            fullfile(plat.home, dirName, "skills"));
        if n > 0
            printInfo(sprintf("Removed %d of this setup's own links in ~/%s/skills for installer-managed groups,", n, dirName));
            printInfo("so the installer can put its copies back (it keeps them updated).");
        end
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
            printPreviousInstallHelp(installer, mlRoot, plat, agents, opts);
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
printKV("Storage folder", paths.storage);
if ~isfile(paths.mcpServer) || ~isfolder(paths.matlabTK)
    error("setupMatlabAgents:missingParts", ...
        "The MCP server or MATLAB toolkit is missing from %s. Run setup again without SkipInstall.", paths.storage);
end
useSimulink = hasSimulink && isfile(paths.toolsJson) && isfolder(paths.simulinkTK);
managed = installerManaged(after.storage);

% Remember everything for chooseMatlabSkills and registerMatlabSkills.
if ispref('ClaudeAgenticToolkits'), rmpref('ClaudeAgenticToolkits'); end   % older name
setpref('MatlabAgenticToolkits', ...
    {'StorageFolder', 'ToolkitsFolder', 'MatlabToolkit', 'SimulinkToolkit', 'McpServer', ...
     'ToolsJson', 'InstallerPath', 'MatlabRoot', 'UseSimulink', 'Agents', 'SetupDate'}, ...
    {paths.storage, paths.toolkits, paths.matlabTK, paths.simulinkTK, paths.mcpServer, ...
     paths.toolsJson, installer, mlRoot, useSimulink, cellstr(agents), char(datetime("now"))});
printOK("Saved the paths for chooseMatlabSkills and registerMatlabSkills.");
summary(end+1, :) = ["4 Install toolkits", ternary(opts.SkipInstall, "skipped (SkipInstall)", ...
    strjoin([versionOf(after.versions, "matlab-agentic-toolkit"), versionOf(after.versions, "simulink-agentic-toolkit")], ", "))];

%% ---------------------------------------------------------------- Step 5
printStep(5, "Set up the MCP server for " + agentText);
serverArgs = strings(1, 0);
if useSimulink, serverArgs(end+1) = "--extension-file=" + paths.toolsJson; end
serverArgs(end+1) = "--matlab-root=" + mlRoot;   % the agent starts the server: point it at this MATLAB
mcpFile = fullfile(plat.home, ".cursor", "mcp.json");
if useCursor
    fprintf("\n  Cursor\n");
    printKV("MCP config", mcpFile);
    [mcpResult, mcpMsg] = configureCursorMcp(mcpFile, paths.mcpServer, serverArgs);
    switch mcpResult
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
end
if useClaude
    fprintf("\n  Claude Code\n");
    summary(end+1, :) = ["5 Claude Code MCP", setupClaudeMcp(claudeExe, paths.mcpServer, serverArgs, managed.claudeMcp)];
end

%% ---------------------------------------------------------------- Step 6
printStep(6, "Register the core skills");
groups = {fullfile(paths.matlabTK, "skills-catalog", "matlab-core")};
if useSimulink
    groups{end+1} = fullfile(paths.simulinkTK, "skills-catalog", "model-based-design-core");
else
    printInfo("Simulink not set up: skipping model-based-design-core.");
end
otherAgents = detectOtherAgents(plat);
dirsToLink = skillDirs;
allCounts = struct();
for dirName = dirsToLink
    userSkills = fullfile(plat.home, dirName, "skills");
    fprintf("\n  %s\n", userSkills);
    counts = linkCoreSkills(groups, userSkills, managedFor(managed, dirName), opts.ReplaceSkillCopies, ...
        fullfile(plat.home, dirName, "skills-backup", char(datetime("now", "Format", "yyyyMMdd_HHmmss"))));
    allCounts.(erase(dirName, ".")) = counts;
    summary(end+1, :) = ["6 Core skills ~/" + dirName, coreSummary(counts)]; %#ok<AGROW>
end
if useCursor && ~isempty(otherAgents)
    printThirdPartyReminder(otherAgents);
end

%% ---------------------------------------------------------------- Step 7
printStep(7, "Run tests");
tests = strings(0, 3);                 % [result, check, detail]
tests(end+1, :) = testRow(isfile(paths.mcpServer), "MCP server program", paths.mcpServer);
tests(end+1, :) = testRow(isfolder(paths.matlabTK), "MATLAB Agentic Toolkit", paths.matlabTK);
if useSimulink
    tests(end+1, :) = testRow(isfolder(paths.simulinkTK), "Simulink Agentic Toolkit", paths.simulinkTK);
    tests(end+1, :) = testRow(isfile(paths.toolsJson), "Simulink tools.json", paths.toolsJson);
end
for dirName = dirsToLink
    userSkills = fullfile(plat.home, dirName, "skills");
    nOK = 0; nBad = 0;
    for g = 1:numel(groups)
        if ~isfolder(groups{g}), continue; end
        for s = string(listSkills(groups{g}))
            if isfile(fullfile(userSkills, s, "SKILL.md")), nOK = nOK + 1; else, nBad = nBad + 1; end
        end
    end
    tests(end+1, :) = testRow(nBad == 0 && nOK > 0, "Core skills in ~/" + dirName, sprintf("%d OK, %d missing", nOK, nBad)); %#ok<AGROW>
end
if useCursor
    tests(end+1, :) = [ternary(cursorApp ~= "", "PASS", "WARN"), "Cursor installed", ...
        ternary(cursorApp ~= "", cursorApp, "not found: install Cursor")];
    [ok, detail] = checkCursorMcp(mcpFile, paths.mcpServer);
    tests(end+1, :) = testRow(ok, "Cursor MCP in mcp.json", detail);
end
if useClaude
    if claudeExe == ""
        tests(end+1, :) = ["WARN", "Claude Code MCP server", "Claude Code CLI not found"];
    else
        reg = mcpRegistration(claudeExe);
        tests(end+1, :) = testRow(reg.found && samePath(reg.command, paths.mcpServer), ...
            "Claude Code MCP server", ternary(reg.found, reg.scope, "not registered"));
        if reg.found
            connected = contains(lower(reg.status), "connected") && ~contains(lower(reg.status), "fail");
            tests(end+1, :) = [ternary(connected, "PASS", "WARN"), "Claude Code MCP connects", reg.status];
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
fprintf("\n  Next:\n");
fprintf("   - Restart MATLAB now, before anything else: the toolboxes the installer added are on the\n");
fprintf("     path only after a restart (until then shareMATLABSession and satk_doctor may not be found).\n");
if useSimulink
    fprintf("   - After the restart, run satk_doctor in MATLAB and fix anything it reports.\n");
end
if useCursor
    fprintf("   - Quit and reopen Cursor; in Cursor Settings check that the ""matlab"" MCP server is enabled.\n");
    if ~isempty(otherAgents)
        fprintf("   - In Cursor, turn off Settings > Chat > Third-Party Imports >\n");
        fprintf("     ""Include Third-Party Plugins, Skills, and Other Configs"" so skills don't appear twice.\n");
    end
end
if useClaude
    fprintf("   - Quit and reopen Claude Code (desktop app or CLI) so it loads the MCP server and skills.\n");
end
fprintf(['   - Then run the verification tests (ask your agent):\n' ...
    '   - Test MATLAB:   "Create a variable named k with a value of 5 in the MATLAB workspace,\n' ...
    '                     then plot a sine wave whose amplitude is the value of k."\n' ...
    '   - Test Simulink: "Open the Simulink example sldemo_househeat in MATLAB using\n' ...
    '                     openExample("simulink_general/sldemo_househeatExample"),\n' ...
    '                     then describe the structure of the model."\n' ...
    '   - Run registerMatlabSkills: tick the skill groups you want in the window that opens, and\n' ...
    '     it links them for all projects (choices saved in ~/.agents/chosenMatlabSkills.md).\n' ...
    '     Setup offers to run it for you now.\n\n']);

if opts.AskRegisterSkills
    askToRegisterSkills();
end

if nargout > 0
    setupInfo = paths;
    setupInfo.platform = plat;
    setupInfo.agents = agents;
    setupInfo.versions = after.versions;
    setupInfo.claudeCli = claudeExe;
    setupInfo.cursor = cursorApp;
    setupInfo.mcpFile = mcpFile;
    setupInfo.otherAgents = otherAgents;
    setupInfo.skillCounts = allCounts;
    setupInfo.tests = tests;
end
end

%% ======================================================================
%% Agents
%% ======================================================================

function agents = checkAgents(agents, plat)
% The agents to set up, spelled "Cursor" / "Claude". There is no default.
known = ["Cursor", "Claude"];
found = strings(1, 0);
if findCursor() ~= "", found(end+1) = "Cursor"; end
if findClaudeCli(plat) ~= "" || isfolder(fullfile(plat.home, ".claude")), found(end+1) = "Claude"; end
foundText = ternary(isempty(found), "none", strjoin(found, ", "));
if isempty(agents)
    error("setupMatlabAgents:noAgents", ['Say which coding agents to set up, for example:\n' ...
        '    setupMatlabAgents("Cursor")\n    setupMatlabAgents("Claude")\n' ...
        '    setupMatlabAgents(["Cursor", "Claude"])\nFound on this computer: %s.'], foundText);
end
out = strings(1, 0);
for a = agents
    hit = known(strcmpi(known, a) | (strcmpi(a, "Claude Code") & known == "Claude"));
    if isempty(hit)
        error("setupMatlabAgents:unknownAgent", "Unknown agent ""%s"". Use ""Cursor"" and/or ""Claude"".", a);
    end
    out(end+1) = hit; %#ok<AGROW>
end
agents = unique(out, "stable");
for a = agents(~ismember(agents, found))
    printWarn(a + " was not found on this computer. Its setup is done anyway, so it works once installed.");
end
end

function msg = setupClaudeMcp(claudeExe, server, serverArgs, installerManages)
% Register the "matlab" MCP server with Claude Code at user scope; returns a summary.
if claudeExe == ""
    printWarn("Claude Code CLI ('claude') not found, so the MCP server could not be registered.");
    printInfo("Install Claude Code (https://claude.com/claude-code), then run in a terminal:");
    fprintf("\n    %s\n\n", buildMcpAddCmd("claude", server, serverArgs));
    msg = "WARN: Claude CLI not found";
    return
end
[~, cv] = system(sprintf('%s --version', q(claudeExe)));
printKV("Claude version", strtrim(string(cv)));
reg = mcpRegistration(claudeExe);
if installerManages && reg.found
    printOK("MCP server 'matlab' is managed by the MathWorks installer: left as it is.");
    msg = "managed by MathWorks installer";
elseif reg.found && samePath(reg.command, server) && reg.args == strjoin(serverArgs, " ")
    printOK("MCP server 'matlab' is already registered with these paths: nothing to change.");
    msg = "already registered";
else
    if reg.found
        printInfo("MCP server 'matlab' is registered with other paths: updating it.");
        [~, ~] = system(sprintf('%s mcp remove --scope user matlab', q(claudeExe)));
    end
    cmd = buildMcpAddCmd(claudeExe, server, serverArgs);
    printInfo("Running: " + cmd);
    [status, out] = system(cmd);
    if status == 0
        printOK("MCP server 'matlab' registered for all projects (user scope).");
        msg = ternary(reg.found, "registration updated", "registered");
    else
        fprintf("%s\n", indent(out));
        printWarn(sprintf("'claude mcp add' exited with code %d. Run the command above yourself.", status));
        msg = "WARN: registration failed";
    end
end
end

%% ======================================================================
%% Core skills
%% ======================================================================

function counts = linkCoreSkills(groups, userSkills, managedGroups, replaceCopies, backupDir)
% Link the core skill groups into one skills folder (groups the installer manages
% there are left to it).
if ~isfolder(userSkills), mkdir(userSkills); end
known = linkMap(userSkills);                     % one lookup for the whole folder
counts = struct("already", 0, "new", 0, "updated", 0, "copied", 0, "replaced", 0, "skipped", 0, "managed", 0);
for g = 1:numel(groups)
    grp = groups{g};
    [~, grpName] = fileparts(grp);
    if ~isfolder(grp)
        printWarn("Skill group not found: " + grp);
        continue
    end
    skills = listSkills(grp);
    if any(managedGroups == grpName)
        present = sum(cellfun(@(s) isfile(fullfile(userSkills, s, "SKILL.md")), skills));
        fprintf("    %s: managed by the MathWorks installer (kept up to date by it), %d of %d skills present\n", ...
            grpName, present, numel(skills));
        counts.managed = counts.managed + numel(skills);
        continue
    end
    fprintf("    Group: %s\n", grpName);
    for s = 1:numel(skills)
        r = linkSkill(fullfile(grp, skills{s}), fullfile(userSkills, skills{s}), replaceCopies, backupDir, known);
        counts.(r) = counts.(r) + 1;
    end
end
nSkills = sum(cell2mat(struct2cell(counts)));
nChanged = nSkills - counts.already - counts.managed;
if counts.managed == nSkills && nSkills > 0
    printOK(sprintf("All %d core skills are managed by the MathWorks installer: nothing to change.", nSkills));
elseif nChanged == 0
    printOK(sprintf("No changes: %d core skills already linked%s.", counts.already, ...
        ternary(counts.managed > 0, sprintf(", %d managed by the MathWorks installer", counts.managed), "")));
else
    printOK(sprintf("%d new, %d updated, %d already linked, %d copied, %d copies replaced, %d skipped.", ...
        counts.new, counts.updated, counts.already, counts.copied, counts.replaced, counts.skipped));
end
if counts.copied > 0
    printWarn("Some skills were copied because a link could not be made. Copies do not follow");
    printWarn("toolkit updates: run setup again after each update to refresh them.");
end
if counts.replaced > 0
    printInfo("Replaced copies were moved to: " + backupDir);
end
end

function s = coreSummary(counts)
nSkills = sum(cell2mat(struct2cell(counts)));
nChanged = nSkills - counts.already - counts.managed;
if counts.managed == nSkills && nSkills > 0
    s = sprintf("managed by MathWorks installer (%d)", nSkills);
elseif nChanged == 0
    s = sprintf("no changes (%d linked, %d managed)", counts.already, counts.managed);
else
    s = sprintf("%d of %d changed", nChanged, nSkills);
end
end

%% ======================================================================
%% What the MathWorks installer manages
%% ======================================================================

function m = installerManaged(storage)
% What the MathWorks installer itself manages, from its state.yaml (written when
% its own "configure" step has run; it keeps these updated on every install):
%   m.claude     core skill groups it copies into ~/.claude/skills
%   m.agents     core skill groups it copies into ~/.agents/skills (e.g. for Codex)
%   m.claudeMcp  true when it manages Claude Code's "matlab" MCP server
m = struct("claude", strings(1, 0), "agents", strings(1, 0), "claudeMcp", false);
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yamlListItems(fileread(stateFile));
base = "agentic-registrations/";
dirs = items(items(:, 1) == base + "agent-skills/user/directories", 2);
groups = unique(items(startsWith(items(:, 1), base + "agent-skills/user/skill-groups/"), 2)).';
if any(dirs == ".claude"), m.claude = groups; end
if any(dirs == ".agents"), m.agents = groups; end
m.claude = unique([m.claude, items(startsWith(items(:, 1), base + "claude-code/user/skill-groups/"), 2).']);
m.claudeMcp = any(startsWith(items(:, 1), base + "claude-code/user/mcp-servers/matlab"));
end

function g = managedFor(m, dirName)
g = ternary(dirName == ".claude", m.claude, m.agents);
end

function reportManaged(m, useClaude)
if isempty(m.agents) && ~(useClaude && (~isempty(m.claude) || m.claudeMcp)), return; end
printInfo("The MathWorks installer already manages some of this on this computer (its own configure");
printInfo("step ran here before) and keeps it updated on every install. Setup leaves that to it:");
if ~isempty(m.agents), printKV("  ~/.agents/skills", strjoin(m.agents, ", ")); end
if useClaude && ~isempty(m.claude), printKV("  ~/.claude/skills", strjoin(m.claude, ", ")); end
if useClaude && m.claudeMcp, printKV("  Claude Code MCP", "matlab"); end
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

function n = handBackToInstaller(groups, toolkits, userSkills)
% Remove this setup's own links (and marked copies) for the core groups the
% installer manages, so the installer can put its copies back. Anything else in
% ~/.claude/skills is left alone.
n = 0;
if isempty(groups) || ~isfolder(userSkills), return; end
known = linkMap(userSkills);                     % one lookup for the whole folder
for grp = groups
    for repo = ["matlab-agentic-toolkit", "simulink-agentic-toolkit"]
        grpDir = fullfile(toolkits, repo, "skills-catalog", grp);
        if ~isfolder(grpDir), continue; end
        for skill = string(listSkills(grpDir))
            dst = fullfile(userSkills, skill);
            [dstIsLink, dstTarget] = lookupLink(known, dst);
            if dstIsLink && startsWith(tidyPath(dstTarget), tidyPath(toolkits), "IgnoreCase", ispc)
                removeLink(dst);
                n = n + 1;
            elseif ~dstIsLink && isfile(fullfile(dst, ".copied-by-setup"))   % never delete through a link
                rmdir(dst, "s");
                n = n + 1;
            end
        end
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
    string(fullfile(plat.home, ".local", "share", "MathWorks", "Agentic Toolkits", "v1"))];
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

function found = findPreviousInstall(plat)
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

% Skill links that point into an old installation (one outside call per folder).
for dirName = [".agents", ".claude", ".copilot"]
    skills = fullfile(home, dirName, "skills");
    if ~isfolder(skills), continue; end
    links = listLinks(skills);
    old = links(isOldInstallPath(links(:, 2)), :);
    if ~isempty(old)
        found(end+1, :) = [sprintf("%d skill link(s) to the old install", size(old, 1)), string(skills)]; %#ok<AGROW>
    end
end

% Agent MCP configurations that still start the old MCP server.
mcpFiles = string(fullfile(home, [".claude.json", ".cursor/mcp.json", ".copilot/mcp-config.json", ...
    ".codex/config.toml", ".gemini/settings.json"]));
if plat.isMac
    mcpFiles(end+1) = fullfile(home, "Library", "Application Support", "Code", "User", "mcp.json");
elseif plat.isWindows
    mcpFiles(end+1) = fullfile(getenv("APPDATA"), "Code", "User", "mcp.json");
else
    mcpFiles(end+1) = fullfile(home, ".config", "Code", "User", "mcp.json");
end
for f = mcpFiles
    if isfile(f) && isOldInstallPath(replace(fileread(f), "\\", "\"))
        found(end+1, :) = ["MCP server entry for the old install", f]; %#ok<AGROW>
    end
end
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
    cmd = "for f in " + q(folder) + "/* " + q(folder) + "/.[!.]*; do [ -L ""$f"" ] && printf '%s\t%s\n' ""$f"" ""$(readlink ""$f"")""; done; true";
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

function m = linkMap(folder)
% Every link directly in folder, looked up ONCE: a map from entry name to target.
% Pass it to lookupLink instead of calling linkInfo for each entry: on Windows
% each linkInfo call starts PowerShell (about half a second), this starts it
% once per folder. Returns [] if the listing failed, and lookupLink then falls
% back to linkInfo.
[links, ok] = listLinks(folder);
if ~ok, m = []; return; end
m = containers.Map('KeyType', 'char', 'ValueType', 'char');
for k = 1:size(links, 1)
    m(linkKey(links(k, 1))) = char(links(k, 2));
end
end

function [tf, t] = lookupLink(m, p)
% Like linkInfo(p), but from a map made by linkMap for p's folder.
if ~isa(m, 'containers.Map')
    [tf, t] = linkInfo(p);
    return
end
key = linkKey(p);
tf = isKey(m, key);
if tf, t = strtrim(string(m(key))); else, t = ""; end
end

function key = linkKey(p)
[~, n, e] = fileparts(string(p));
key = char(n + e);
if ispc, key = lower(key); end    % Windows file names ignore case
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
printInfo("The MathWorks installer must remove it before it installs, and it does that only when");
printInfo("you run it yourself in a terminal. If step 4 stops because of this, setup shows you how.");
fprintf("\n");
end

function printPreviousInstallHelp(installer, mlRoot, plat, agents, opts)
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
rerun = "setupMatlabAgents([""" + strjoin(agents, """, """) + """], SkipInstall=true";
if mlRoot ~= string(matlabroot), rerun = rerun + ", MatlabRoot=""" + mlRoot + """"; end
rerun = rerun + ")";
guide = "https://github.com/matlab/simulink-agentic-toolkit/blob/main/Migrate-from-Previous-Installation.md";

fprintf("\n");
printWarn("It seems a previous installation of the toolkits is on this computer.");
fprintf(['\n' ...
    '  The newer MathWorks Agentic Toolkit Installer (v0.4.0, released 19 November 2026,\n' ...
    '  and later) requires older installations, made with setupAgenticToolkit or the\n' ...
    '  earlier agent-driven setup, to be deleted before it installs the toolkits. The\n' ...
    '  installer deletes them for you, but only as part of a manual install, where you\n' ...
    '  confirm the removal. It cannot do this when it is started from MATLAB.\n\n' ...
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
% Where Cursor is installed ("" if not found).
app = "";
if ismac
    for c = ["/Applications/Cursor.app", string(fullfile(getenv("HOME"), "Applications", "Cursor.app"))]
        if isfolder(c), app = c; return; end
    end
    return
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

function agents = detectOtherAgents(plat)
% Other coding agents on this computer whose skill folders Cursor also loads.
agents = strings(1, 0);
if isfolder(fullfile(plat.home, ".claude")) || findClaudeCli(plat) ~= ""
    agents(end+1) = "Claude Code";
end
if isfolder(fullfile(plat.home, ".codex")) || findOnPath("codex") ~= ""
    agents(end+1) = "Codex";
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

function printThirdPartyReminder(otherAgents)
% Cursor also loads Claude Code's and Codex's skill folders unless that is turned off.
folders = ".agents/skills";
if any(otherAgents == "Claude Code"), folders(end+1) = ".claude/skills"; end
if any(otherAgents == "Codex"), folders(end+1) = ".codex/skills"; end
docs = "https://cursor.com/docs/skills#skill-directories";
fprintf("\n");
printNote("Cursor and " + strjoin(otherAgents, " and ") + " are both installed, so the skills might appear " + ...
    "twice in Cursor, as it looks at both " + strjoin(folders, " and ") + ".");
fprintf("         Make sure you turn off Cursor looking at third-party extensions for skills:\n");
fprintf("         Cursor Settings > Chat > Third-Party Imports > ""Include Third-Party Plugins, Skills, and Other Configs"".\n");
fprintf("         For more details: <a href=""matlab:web('%s','-browser')"">%s</a>\n", docs, docs);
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
% Offer to run registerMatlabSkills: choose the skill groups, then link them for all projects.
question = "Choose which skills you would like to enable for this user.";
if askChoice("Register skills", question, ["Run now", "Later"], "Run now") ~= "Run now"
    printInfo("You can do this later by calling registerMatlabSkills.");
    return
end
try
    registerMatlabSkills();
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
%% Skill links (symlinks on macOS/Linux, junctions on Windows)
%% ======================================================================

function names = listSkills(groupDir)
% Skill folders = sub-folders of the group that contain a SKILL.md.
d = dir(groupDir);
d = d([d.isdir] & ~startsWith({d.name}, "."));
names = {d.name};
names = names(cellfun(@(n) isfile(fullfile(groupDir, n, "SKILL.md")), names));
end

function result = linkSkill(src, dst, replaceCopies, backupDir, known)
% Make dst point to src, changing only what is not already right. Returns
% "already", "new", "updated", "copied", "replaced" or "skipped". known is the
% linkMap of dst's folder, so no outside call is needed to check dst.
[~, name] = fileparts(dst);
[dstIsLink, dstTarget] = lookupLink(known, dst);
if dstIsLink
    if samePath(dstTarget, src)
        fprintf("    = %-40s already linked\n", name);
        result = "already";
        return
    end
    removeLink(dst);                             % stale or broken link: re-point it
    how = makeLinkOrCopy(src, dst);
    fprintf("    ~ %-40s link updated%s\n", name, ternary(how == "copied", " (copied: link failed)", ""));
    result = ternary(how == "copied", "copied", "updated");
elseif ~dstIsLink && isfile(fullfile(dst, ".copied-by-setup"))
    rmdir(dst, "s");                             % our own copy from an earlier run: refresh it
    how = makeLinkOrCopy(src, dst);
    fprintf("    ~ %-40s earlier copy refreshed (%s)\n", name, how);
    result = ternary(how == "copied", "copied", "updated");
elseif isfolder(dst) || isfile(dst)
    if ~replaceCopies
        fprintf("    ! %-40s a copy already exists - left alone (ReplaceSkillCopies=false)\n", name);
        result = "skipped";
        return
    end
    if ~isfolder(backupDir), mkdir(backupDir); end
    movefile(dst, fullfile(backupDir, name));
    how = makeLinkOrCopy(src, dst);
    fprintf("    ~ %-40s copy replaced by %s (old copy backed up)\n", name, ternary(how == "copied", "a fresh copy", "a link"));
    result = ternary(how == "copied", "copied", "replaced");
else
    how = makeLinkOrCopy(src, dst);
    fprintf("    + %-40s %s\n", name, ternary(how == "copied", "copied (link failed)", "linked"));
    result = ternary(how == "copied", "copied", "new");
end
end

function [tf, t] = linkInfo(p)
% Whether p is a link (symlink or junction, even a broken one) and where it
% points, from ONE outside call: readlink on macOS/Linux, PowerShell on Windows.
% Look a path up once with this and reuse the answer: on Windows each call
% starts PowerShell, which takes about half a second.
if ispc
    [type, t] = winLinkInfo(p);
    tf = type ~= "";
else
    [st, t] = system(sprintf('readlink %s', q(p)));   % exit 0 only for a symlink
    tf = st == 0;
    if ~tf, t = ""; end
end
t = strtrim(string(t));
end

function tf = isLink(p)
% True for a symlink or junction, even a broken one.
tf = linkInfo(p);
end

function [type, target] = winLinkInfo(p)
% Windows: link type and target from PowerShell (works without admin rights,
% unlike fsutil). type is "" when p is not a link.
lit = replace(string(p), "'", "''");
cmd = "powershell -NoProfile -NonInteractive -Command ""$i = Get-Item -LiteralPath '" + lit + ...
    "' -Force -ErrorAction SilentlyContinue; if ($i -and $i.LinkType) { $i.LinkType; $i.Target }""";
[st, out] = system(char(cmd));
type = ""; target = "";
lines = splitlines(strtrim(string(out)));
if st ~= 0 || lines(1) == "", return; end
type = lines(1);
if numel(lines) >= 2, target = regexprep(lines(2), "^\\\\\?\?\\", ""); end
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

function how = makeLinkOrCopy(src, dst)
% Link dst -> src. If the system refuses (e.g. network or synced home folder,
% locked-down machine), copy the folder instead and mark the copy so a later run
% refreshes it. Returns "linked" or "copied".
if ispc
    [st, out] = system(sprintf('mklink /J %s %s', q(dst), q(src)));
else
    [st, out] = system(sprintf('ln -s %s %s', q(src), q(dst)));
end
if st == 0 && isfolder(dst)
    how = "linked";
    return
end
if isLink(dst), removeLink(dst); end
[ok, msg] = copyfile(src, dst);
if ~ok
    error("setupMatlabAgents:linkFailed", "Could not link or copy %s -> %s:\n%s\n%s", ...
        dst, src, strtrim(out), msg);
end
writelines("Copied by the MATLAB agentic setup scripts because a link could not be made." + newline + ...
    "Run setupMatlabAgents (or registerMatlabSkills) again to refresh it.", fullfile(dst, ".copied-by-setup"));
how = "copied";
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
function printNote(msg), fprintf("  [NOTE] %s\n", msg); end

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

function cmd = buildMcpAddCmd(claudeExe, server, serverArgs)
% claude mcp add --scope user matlab -- <server> <args...>
cmd = sprintf('%s mcp add --scope user matlab -- %s', q(claudeExe), q(server));
for k = 1:numel(serverArgs)
    cmd = cmd + " " + q(serverArgs(k));
end
cmd = char(cmd);
end

