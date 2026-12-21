function setupInfo = setupMatlabAgents(agents, opts)
%SETUPMATLABAGENTS  Install or update the MATLAB & Simulink Agentic Toolkits for all your coding agents.
%
%   setupMatlabAgents()                         % all agents (the default)
%   setupMatlabAgents("Cursor")                 % Cursor, Grok Build and Devin only
%   setupMatlabAgents("GrokBuild")              % the same: Cursor, Grok Build and Devin only
%   setupMatlabAgents("Devin")                  % the same: Cursor, Grok Build and Devin only
%   setupMatlabAgents(Name=Value, ...)
%   setupMatlabAgents(AgentFolders=f)           % also look for the agents' commands in folders f
%   info = setupMatlabAgents(...)
%
%   By default every coding agent is set up, so you can use any of them:
%     Claude Code, Codex, GitHub Copilot, OpenCode  by the MathWorks Agentic
%                 Toolkit Installer ("configure"): every one of these it finds on this
%                 computer gets the skills (copied into ~/.claude/skills,
%                 ~/.codex/skills, ~/.copilot/skills and OpenCode's skills folder,
%                 marked .mathworks-managed) and the MCP server.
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
%     Devin       Devin CLI ("devin", 3000.3 or later) or Devin Desktop, not supported
%                 by the installer either: set up here like Cursor, when it is found
%                 (~/.local/bin, the path, or inside Devin.app). The skills are copied
%                 into ~/.config/devin/skills and the MCP server is added to
%                 ~/.config/devin/mcp_config.json (Windows: %APPDATA%\devin). Devin
%                 also loads other agents' skills; a note says how to turn that off.
%   setupMatlabAgents("Cursor"), ("GrokBuild") and ("Devin") do the same: they skip
%   the installer's agents and set up Cursor, Grok Build and Devin, each one that is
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
%     Step 1  Existing toolkits: show installed vs latest versions (with
%             IncludePolyspace=true, the Polyspace toolkit's too) and what will be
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
%             and which agents are installed. With IncludePolyspace=true, also
%             asks about Polyspace and looks for it.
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
%             Devin, when found: the same entry in ~/.config/devin/mcp_config.json.
%             The other agents' MCP server is set up by the installer in step 6.
%     Step 6  Register the skills: runs REGISTERMATLABSKILLS with your saved choices
%             (the required group model-based-design-core when Simulink is installed,
%             plus the groups you chose). It runs the installer's
%             "configure" for Claude Code, Codex, GitHub Copilot and OpenCode and copies the
%             same skills for Cursor, Grok Build and Devin. Every run deletes the marked copies and copies
%             them again, so do not edit them. Folders without a marker are left alone.
%     Step 7  Run tests: the toolkits, Cursor's, Grok Build's and Devin's skills and MCP entries (when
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
%     AgentFolders        Extra folders that hold the agents' commands (claude, codex,
%                         copilot, cursor, grok, devin), for agents that are not on the
%                         system PATH, for example agents a company portal manages.
%                         Searched first, and put in front of the PATH the MathWorks
%                         installer runs with. Saved, so later runs (and
%                         registerMatlabSkills) use them too; [] clears them. Without
%                         it, only the usual install folders and the PATH are searched.
%                         Default: the saved folders.
%     IncludePolyspace    true = also set up the Polyspace Agentic Toolkit (MCP server and
%                         skills) in every agent. Asks first, then warns when Polyspace
%                         is not found on this computer. Saved, so later runs (and
%                         registerMatlabSkills) keep it; false removes it again.
%                         Default: the saved choice, or false: MATLAB and Simulink only.
%
%   See also REGISTERMATLABSKILLS.

arguments
    agents (1,:) string = strings(1, 0)
    opts.MatlabRoot (1,1) string = string(matlabroot)
    opts.InstallerPath (1,1) string = ""
    opts.SkipInstall (1,1) logical = false
    opts.ReplaceSkillCopies (1,1) logical = true
    opts.FixStartup (1,1) logical = true
    opts.DisableTelemetry (1,1) logical = false
    opts.AskRegisterSkills (1,1) logical = true
    opts.AgentFolders (1,:) string {mustBeFolder} = agentSetup.internal.agentFolders()
    opts.IncludePolyspace (1,1) logical = agentSetup.internal.polyspace.saved()
end
import agentSetup.internal.*
import agentSetup.internal.util.*

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("setupMatlabAgents:oldRelease", "setupMatlabAgents needs MATLAB R2023a or later. This is R%s.", version("-release"));
end
% Everything the steps share, in one struct: each step adds to it, and to s.summary,
% the [step, result] rows of the final table.
agentFolders(opts.AgentFolders);       % saved: registerMatlabSkills and later runs use them too
s.opts = opts;
s.targetRel = platform.matlabRootRelease(opts.MatlabRoot);   % MatlabRoot must be R2023a or later too
s.plat = platform.detect();
[s.mode, s.explicitInstallerAgent] = parseAgents(agents);
s.useInstaller = s.mode == "all";   % "all": every agent. "Cursor": Cursor, Grok Build and Devin only.
s.agents = agent.list();            % the agents set up here, not by the installer
s.agentText = ternary(s.useInstaller, "all coding agents", strjoin([s.agents.Name], " and "));
s.setupDir = fullfile(s.plat.home, ".matlab-agentic-setup");
s.summary = strings(0, 2);
s.t0 = tic;
if nargout > 0, setupInfo = struct(); end

printBanner("MATLAB & Simulink Agentic Toolkits -> " + s.agentText + " (install or update)");
s = existingToolkits(s);            % step 1, ends with the one question
if s.cancelled, return; end
s = checkSystem(s);                 % step 2
s = downloadInstaller(s);           % step 3
s = installToolkits(s);             % step 4
s = setUpMcpServer(s);              % step 5
s = registerSkills(s);              % step 6
s = runTests(s);                    % step 7
printSummary(s);
if nargout > 0
    setupInfo = s.paths;
    setupInfo.platform = s.plat;
    setupInfo.mode = s.mode;
    setupInfo.versions = s.after.versions;
    setupInfo.claudeCli = s.claudeExe;
    for k = 1:numel(s.agents)       % where each agent is installed ("" if not found): cursor, grok, devin
        setupInfo.(s.agents(k).Key) = s.where(k);
    end
    setupInfo.skills = s.reg;
    setupInfo.tests = s.tests;
end
end

%% ======================================================================
%% The steps
%% ======================================================================

function s = existingToolkits(s)
% Step 1: what is installed, what is new, a previous installation; then ask once.
import agentSetup.internal.*
import agentSetup.internal.util.*
printStep(1, "Existing toolkits");
s.components = struct( ...
    "name", {"MATLAB Agentic Toolkit", "Simulink Agentic Toolkit", "MATLAB MCP Server", "Agentic Toolkit Installer"}, ...
    "repo", {"matlab-agentic-toolkit", "simulink-agentic-toolkit", "matlab-mcp-server", "agentic-toolkit-installer"}, ...
    "org",  "matlab");
if s.opts.IncludePolyspace   % the installer installs it too; list it when it is set up
    s.components(end+1) = struct("name", "Polyspace Agentic Toolkit", ...
        "repo", "polyspace-agentic-toolkit", "org", "mathworks");
end
found = installer.agentsFound(s.plat);
if s.useInstaller
    printKV("Agents to set up", "every agent found on this computer");
    printKV("Installer agents found", ternary(isempty(found), "none (Claude Code, Codex, GitHub Copilot, OpenCode)", strjoin(found, ", ")));
    if s.explicitInstallerAgent
        printInfo("The MathWorks installer sets up every supported agent it finds (Claude Code, Codex,");
        printInfo("GitHub Copilot, OpenCode), not only the one you named. " + strjoin([s.agents.Name], " and ") + ...
            " are set up too when installed.");
    end
else
    printKV("Agents to set up", s.agentText + " only (each one found on this computer)");
end
s.before = installer.readInstalled(s.plat, s.setupDir, s.opts.InstallerPath);
printKV("Installed in", ternary(s.before.storage == "", "(nothing installed yet)", s.before.storage));
reportManaged(installer.managed(s.before.storage), s.useInstaller, s.agentText);
s.mwSkills = legacy.mathworksSkillNames(s.plat, s.before.storage);   % to spot unmarked copies of them
s.previous = legacy.findPreviousInstall(s.plat, s.mwSkills);
legacy.reportPreviousInstall(s.previous);
printInfo("Checking GitHub for the latest releases ...");
latest = installer.latestReleases([s.components.org] + "/" + [s.components.repo]);
fprintf("\n  %-27s %-16s %-16s %s\n", "Component", "Installed", "Latest", "Action");
fprintf("  %s\n", repmat('-', 1, 76));
nChanges = 0;
for c = s.components
    inst = versionOf(s.before.versions, c.repo);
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
if s.before.storage == ""
    printInfo("First install: the toolkits will be downloaded and installed.");
    question = "Install the MATLAB & Simulink Agentic Toolkits for " + s.agentText + "?";
elseif nChanges == 0
    printOK("Everything is up to date.");
    question = "Everything is already up to date. Run the installer again anyway?";
else
    printInfo("The toolkits are updated in place (MathWorks' recommended update): the old");
    printInfo("versions above are replaced. Nothing is uninstalled.");
    question = "Update the toolkits listed above? The old versions will be replaced.";
end
if s.opts.SkipInstall
    printInfo("SkipInstall = true: the installer will not be run.");
    question = "Re-check " + s.agentText + ", the core skills and the tests (no install)?";
end
if ~isempty(s.previous)
    question = question + " The previous installation found above is removed first.";
end
s.cancelled = askChoice("Install or update", question, ["Install/Update", "Cancel"], "Install/Update") ~= "Install/Update";
if s.cancelled
    printWarn("Cancelled: nothing was changed.");
    return
end
fprintf("\n");
legacy.checkStartupFile(s.opts.FixStartup);
hadPrevious = ~isempty(s.previous);
if hadPrevious
    % Remove it here, from MATLAB, as the manual-install guide does: the installer
    % removes it only when run interactively, and is slow or hangs doing so. What is
    % left afterwards is caught in step 4, which then shows the terminal steps.
    s.previous = legacy.removePreviousInstall(s.plat, s.mwSkills);
end
s.summary(end+1, :) = ["1 Existing toolkits", ternary(s.before.storage == "", "first install", ...
    sprintf("%d to install or replace", nChanges)) + ternary(~hadPrevious, "", ...
    ternary(isempty(s.previous), ", previous installation removed", ", previous installation partly removed"))];
end

function s = checkSystem(s)
% Step 2: MATLAB, Simulink, the OS, and which agents are installed.
import agentSetup.internal.*
import agentSetup.internal.util.*
printStep(2, "System");
s.mlRoot = char(s.opts.MatlabRoot);
simVer = ver("simulink");
s.hasSimulink = ~isempty(simVer) && license("test", "Simulink");
printKV("Operating system", s.plat.label + ", " + platform.osVersion());
printKV("Installer file", s.plat.asset);
printKV("MATLAB", "R" + version("-release") + "  (" + string(version) + ")");
printKV("matlabroot", s.mlRoot);
if ~samePath(s.mlRoot, matlabroot)
    printKV("MatlabRoot release", s.targetRel);
end
if isempty(simVer)
    printKV("Simulink", "not installed (MATLAB-only setup)");
else
    printKV("Simulink", "version " + simVer(1).Version + ternary(s.hasSimulink, ", licensed", ", no licence available"));
end
printKV("Home folder", s.plat.home);
if ~isempty(agentFolders())
    printKV("Agent folders", strjoin(agentFolders(), pathsep) + "  (AgentFolders: searched first)");
end
s.where = arrayfun(@(a) a.locate(), s.agents);
for k = 1:numel(s.agents)
    printKV(s.agents(k).Product, ternary(s.where(k) == "", "not found: skipped (install it, then run setup again)", s.where(k)));
end
s.claudeExe = installer.claudeCli(s.plat);
if s.useInstaller
    printKV("Claude Code", ternary(s.claudeExe == "", "not found", s.claudeExe));
    printKV("Codex", ternary(findCommand("codex") == "", "not found", findCommand("codex")));
    printKV("GitHub Copilot CLI", ternary(findCommand("copilot") == "", "not found", findCommand("copilot")));
    printKV("OpenCode", ternary(installer.openCodeCli() == "", "not found", installer.openCodeCli()));
end
if ~isfolder(s.mlRoot)
    error("setupMatlabAgents:badRoot", "MatlabRoot does not exist: %s", s.mlRoot);
end
s.polyspace = "";                      % what was found, when Polyspace is included
if polyspace.ask(s.opts.IncludePolyspace)
    s.polyspace = polyspace.report(polyspace.findInstall(), s.useInstaller);
end
printOK("System checked.");
s.summary(end+1, :) = ["2 System", s.targetRel + ternary(s.hasSimulink, " + Simulink", " (no Simulink)") + ", " + s.plat.label];
end

function s = downloadInstaller(s)
% Step 3: the latest Agentic Toolkit Installer for this OS (or InstallerPath).
import agentSetup.internal.*
import agentSetup.internal.util.*
printStep(3, "Download the agentic installer");
s.installer = installer.download(s.plat, s.setupDir, s.opts.InstallerPath);
instVer = installer.programVersion(s.installer);
printKV("Installer version", ternary(instVer == "", "(unknown)", instVer));
s.summary(end+1, :) = ["3 Download installer", ternary(instVer == "", "done", instVer)];
end

function s = installToolkits(s)
% Step 4: "install --skip-configure", the Before -> After table, and the paths
% saved for registerMatlabSkills.
import agentSetup.internal.*
import agentSetup.internal.util.*
printStep(4, "Install the agentic toolkits");
opts = s.opts;
if ~opts.SkipInstall
    % Skill links made by older versions of these scripts: remove them first, so they
    % are not in the installer's way.
    if s.before.storage ~= ""
        legacy.cleanUpOldSetup(fullfile(s.plat.home, [".agents", ".claude", ".cursor"], "skills"), ...
            fullfile(s.before.storage, "toolkits"));
    end
    cmd = sprintf('install --non-interactive --skip-configure --matlab-root=%s', q(s.mlRoot));
    if opts.DisableTelemetry, cmd = cmd + " --disable-telemetry"; end
    fprintf("\n  MathWorks Agentic Toolkit Installer: install\n");
    printInfo("Running: agentic-toolkit-installer " + cmd);
    printInfo("This can take a few minutes; the installer's output follows:");
    fprintf("\n");
    [st, out] = installer.run(s.installer, cmd, true);
    fprintf("\n");
    if st ~= 0
        % The installer will not remove a previous installation unattended
        % (matlab/agentic-toolkit-installer issue #12).
        if ~isempty(regexp(out, "(?i)previous install|migrat", "once"))
            legacy.printPreviousInstallHelp(s.installer, s.mlRoot, s.plat, s.mode, opts);
            error("setupMatlabAgents:previousInstall", ...
                "The installer must remove a previous installation first. Follow the steps above.");
        end
        if ~isempty(s.previous)
            printInfo("Step 1 found a previous installation. If the output above is about it, run the");
            printInfo("installer yourself once in a terminal: " + q(s.installer) + " install --skip-configure");
        end
        error("setupMatlabAgents:installFailed", "The installer exited with code %d. See its output above.", st);
    end
    printOK("Installer finished.");
    % The installer finishes without error even when it did not find this MATLAB;
    % then it installed no MATLAB toolboxes (shareMATLABSession, satk_doctor).
    if contains(out, "Unable to find MATLAB", "IgnoreCase", true) || ...
            ~contains(out, "Installing toolkits for R", "IgnoreCase", true)
        printWarn("The installer output does not show 'Installing toolkits for R20xx': it may not have");
        printWarn("found MATLAB at " + string(s.mlRoot) + ", so the MATLAB toolboxes may be missing.");
        printWarn("Check the output above. If it says 'Unable to find MATLAB', run setup again with");
        printWarn("MatlabRoot set to your MATLAB installation (not its bin folder).");
    end
else
    printInfo("SkipInstall = true: not running 'install'.");
end

[s.after, statusOut] = installer.status(s.installer);
if s.after.storage == ""
    fprintf("%s\n", indent(statusOut));
    error("setupMatlabAgents:noStorage", ...
        "Could not find the 'Storage:' line in the installer status output (shown above).");
end
fprintf("\n  %-27s %-16s %s\n", "Component", "Before", "After");
fprintf("  %s\n", repmat('-', 1, 60));
for c = s.components([s.components.repo] ~= "agentic-toolkit-installer")
    was = versionOf(s.before.versions, c.repo);
    now_ = versionOf(s.after.versions, c.repo);
    fprintf("  %-27s %-16s %s%s\n", c.name, ternary(was == "", "-", was), ternary(now_ == "", "-", now_), ...
        ternary(was ~= "" && was ~= now_, "   (updated)", ""));
end
fprintf("\n");

storage = s.after.storage;
p.storage    = storage;
p.mcpServer  = fullfile(storage, "bin", s.plat.serverName);
p.toolkits   = fullfile(storage, "toolkits");
p.matlabTK   = fullfile(p.toolkits, "matlab-agentic-toolkit");
p.simulinkTK = fullfile(p.toolkits, "simulink-agentic-toolkit");
p.toolsJson  = fullfile(p.simulinkTK, "tools", "tools.json");
p.matlabToolsJson = fullfile(p.matlabTK, "tools-catalog", "matlab-core", "tools.json");
s.paths = p;
printKV("Storage folder", p.storage);
if ~isfile(p.mcpServer) || ~isfolder(p.matlabTK)
    error("setupMatlabAgents:missingParts", ...
        "The MCP server or MATLAB toolkit is missing from %s. Run setup again without SkipInstall.", p.storage);
end
s.useSimulink = s.hasSimulink && isfile(p.toolsJson) && isfolder(p.simulinkTK);
if s.plat.isMac   % Gatekeeper must not block the server when an agent starts it
    for f = [string(p.mcpServer), fullfile(storage, "bin", "polyspace-mcp-server")]
        [~, ~] = system(sprintf('xattr -d com.apple.quarantine %s 2>/dev/null', q(f)));
    end
end

% Remember everything for registerMatlabSkills.
if ispref('ClaudeAgenticToolkits'), rmpref('ClaudeAgenticToolkits'); end   % older name
setpref('MatlabAgenticToolkits', ...
    {'StorageFolder', 'ToolkitsFolder', 'MatlabToolkit', 'SimulinkToolkit', 'McpServer', ...
     'ToolsJson', 'InstallerPath', 'MatlabRoot', 'UseSimulink', 'Agents', 'SetupDate'}, ...
    {p.storage, p.toolkits, p.matlabTK, p.simulinkTK, p.mcpServer, ...
     p.toolsJson, s.installer, s.mlRoot, s.useSimulink, char(s.mode), char(datetime("now"))});
printOK("Saved the paths for registerMatlabSkills.");
s.summary(end+1, :) = ["4 Install toolkits", ternary(opts.SkipInstall, "skipped (SkipInstall)", ...
    strjoin([versionOf(s.after.versions, "matlab-agentic-toolkit"), versionOf(s.after.versions, "simulink-agentic-toolkit")], ", "))];
end

function s = setUpMcpServer(s)
% Step 5: the "matlab" MCP server entry for each agent set up here. Built from
% state.yaml exactly as the installer's configure builds it for its agents: no
% --matlab-root, no other options.
import agentSetup.internal.*
import agentSetup.internal.installer.*
import agentSetup.internal.util.*
printStep(5, "Set up the MCP server");
p = s.paths;
serverArgs = installer.serverArgs(p.storage);
if isempty(serverArgs) && s.useSimulink          % no state.yaml: at least the Simulink tools
    serverArgs = ["--extension-file", string(p.toolsJson)];
end
if (s.opts.DisableTelemetry || installer.telemetryOff(p.storage)) && ~any(serverArgs == "--disable-telemetry")
    serverArgs(end+1) = "--disable-telemetry";
end
for k = 1:numel(s.agents)
    a = s.agents(k);
    row = "5 " + a.Name + " MCP";
    fprintf("\n  %s\n", a.Product);
    if s.where(k) == ""
        printInfo(a.Product + " not found: skipped, the same way the installer skips agents it does not find.");
        s.summary(end+1, :) = [row, "skipped (" + a.Product + " not found)"];
        continue
    end
    file = a.mcpFile(s.plat.home);
    printKV("MCP config", file);
    [result, msg] = a.setServer(file, "matlab", p.mcpServer, serverArgs);
    switch result
        case "already"
            printOK("MCP server 'matlab' is already in " + a.McpFileName + " with these paths: nothing to change.");
            s.summary(end+1, :) = [row, "already configured"];
        case {"added", "updated"}
            printOK("MCP server 'matlab' " + result + " in " + a.McpFileName + " (all projects)." + msg);
            s.summary(end+1, :) = [row, result];
        otherwise
            printWarn(msg);
            a.printManualEntry(file, "matlab", p.mcpServer, serverArgs);
            s.summary(end+1, :) = [row, "WARN: not configured"];
    end
end
if s.useInstaller
    fprintf("\n  Claude Code, Codex, GitHub Copilot, OpenCode\n");
    printInfo("Set up by the MathWorks installer's configure in step 6, together with the skills.");
end
end

function s = registerSkills(s)
% Step 6: registerMatlabSkills with the saved choices, for all projects.
import agentSetup.internal.*
import agentSetup.internal.util.*
printStep(6, "Register the skills");
printInfo("The required groups plus your saved choices (change them with registerMatlabSkills).");
try
    reg = registerMatlabSkills(Scope="user", Choose=false, Source="local", ShowBanner=false, ...
        ReplaceSkillCopies=s.opts.ReplaceSkillCopies);
catch err
    printWarn("Registering the skills failed: " + err.message);
    reg = struct("skills", strings(0, 3), "installer", "WARN: failed");
end
for a = s.agents                     % registerMatlabSkills returns early when cancelled
    if ~isfield(reg, a.Key) || ~isfield(reg.(a.Key), "copied"), reg.(a.Key) = struct("copied", 0); end
end
if s.useInstaller
    s.summary(end+1, :) = ["6 Installer agents", ternary(reg.installer == "", "not run", reg.installer)];
end
for k = 1:numel(s.agents)
    a = s.agents(k);
    s.summary(end+1, :) = ["6 " + a.Name + " skills", ternary(s.where(k) == "", "skipped (" + a.Product + " not found)", ...
        sprintf("%d copied to %s/skills", reg.(a.Key).copied, a.homeFolderText()))];
end
if s.polyspace ~= ""
    if ~polyspace.included()
        printWarn("The installer did not install the Polyspace toolkit, so it is not set up.");
        s.polyspace = "WARN: the Polyspace toolkit is not installed";
    end
    s.summary(end+1, :) = ["6 Polyspace", s.polyspace];
end
s.reg = reg;
end

function s = runTests(s)
% Step 7: the toolkits, each agent's skills and MCP entry, and the installer's agents.
import agentSetup.internal.*
import agentSetup.internal.util.*
printStep(7, "Run tests");
p = s.paths;
tests = strings(0, 3);                 % [result, check, detail]
tests(end+1, :) = testRow(isfile(p.mcpServer), "MCP server program", p.mcpServer);
tests(end+1, :) = testRow(isfolder(p.matlabTK), "MATLAB Agentic Toolkit", p.matlabTK);
tests(end+1, :) = testRow(isfile(p.matlabToolsJson), "MATLAB tools.json", p.matlabToolsJson);
if s.useSimulink
    tests(end+1, :) = testRow(isfolder(p.simulinkTK), "Simulink Agentic Toolkit", p.simulinkTK);
    tests(end+1, :) = testRow(isfile(p.toolsJson), "Simulink tools.json", p.toolsJson);
end
nWanted = size(s.reg.skills, 1);
for k = 1:numel(s.agents)
    a = s.agents(k);
    if s.where(k) == ""
        tests(end+1, :) = ["SKIP", a.Product, "not found on this computer: not set up"]; %#ok<AGROW>
        continue
    end
    nMarked = numel(skills.markedFolders(a.skillsFolder(s.plat.home), skills.marker()));
    tests(end+1, :) = testRow(nWanted > 0 && nMarked == nWanted, a.Name + " skills", ...
        sprintf("%d of %d in %s/skills", nMarked, nWanted, a.homeFolderText())); %#ok<AGROW>
    [ok, detail] = a.checkServer(a.mcpFile(s.plat.home), "matlab", p.mcpServer);
    tests(end+1, :) = testRow(ok, a.Name + " MCP in " + a.McpFileName, detail); %#ok<AGROW>
    if polyspace.included()
        [ok, detail] = a.checkServer(a.mcpFile(s.plat.home), "polyspace", polyspace.serverFile());
        tests(end+1, :) = testRow(ok, a.Name + " Polyspace MCP", detail); %#ok<AGROW>
    end
end
s.configured = strings(0, 2);
if s.useInstaller
    s.configured = installer.agentStatus(s.installer);
    if isempty(s.configured)
        tests(end+1, :) = ["WARN", "Installer agents", "none set up (no Claude Code, Codex, GitHub Copilot or OpenCode found)"];
    end
    for k = 1:size(s.configured, 1)
        tests(end+1, :) = [ternary(contains(s.configured(k, 2), "MCP configured"), "PASS", "WARN"), ...
            s.configured(k, 1), s.configured(k, 2)]; %#ok<AGROW>
    end
    if s.claudeExe ~= ""
        regInfo = installer.claudeMcpStatus(s.claudeExe);
        if regInfo.found
            connected = contains(lower(regInfo.status), "connected") && ~contains(lower(regInfo.status), "fail");
            tests(end+1, :) = [ternary(connected, "PASS", "WARN"), "Claude Code MCP connects", regInfo.status];
        end
    end
end
if s.polyspace ~= ""
    tests(end+1, :) = [ternary(startsWith(s.polyspace, "WARN"), "WARN", "PASS"), "Polyspace", erase(s.polyspace, "WARN: ")];
end
rehash toolboxcache
hasShare = exist("shareMATLABSession", "file") > 0;
tests(end+1, :) = [ternary(hasShare, "PASS", "WARN"), "shareMATLABSession", ...
    ternary(hasShare, "available", "not found yet: restart MATLAB")];
for k = 1:size(tests, 1)
    fprintf("  [%-4s] %-28s %s\n", tests(k, 1), tests(k, 2), tests(k, 3));
end
s.summary(end+1, :) = ["7 Run tests", sprintf("%d passed, %d warnings, %d failed", ...
    sum(tests(:, 1) == "PASS"), sum(tests(:, 1) == "WARN"), sum(tests(:, 1) == "FAIL"))];
s.tests = tests;
end

function printSummary(s)
% The summary table, the offer to register user-level skills, and the next steps.
import agentSetup.internal.util.*
fprintf("\n%s\n  Summary (%.0f s)\n%s\n", repmat('=', 1, 78), toc(s.t0), repmat('=', 1, 78));
for k = 1:size(s.summary, 1)
    fprintf("  %-26s %s\n", s.summary(k, 1), s.summary(k, 2));
end
if any(s.tests(:, 1) == "FAIL")
    printWarn("Some tests failed: see Step 7 above.");
end
if s.opts.AskRegisterSkills
    askToRegisterSkills();
end

% Last, and short, so it is not lost after the skill registration output.
agentNames = s.configured(contains(s.configured(:, 2), "MCP configured"), 1).';
agentNames = [agentNames, [s.agents(s.where ~= "").Name]];
fprintf("\n%s\n", repmat('=', 1, 78));
fprintf("  Toolkits installed.\n");
if isempty(agentNames)
    fprintf("  No coding agent was found to set up.\n");
else
    fprintf("  Agents set up: %s%s.\n", strjoin(agentNames, ", "), ...
        ternary(s.useSimulink, ", with the required skills registered", ""));
end
fprintf("\n  Next steps:\n");
fprintf("    1. Restart MATLAB%s.\n", ternary(s.useSimulink, ", then run satk_doctor", ""));
fprintf("    2. Restart your coding agent.\n");
fprintf("    3. Try working with MATLAB from your agent.\n");
fprintf("%s\n\n", repmat('=', 1, 78));
end

%% ======================================================================
%% Helpers
%% ======================================================================

function reportManaged(m, useInstaller, agentText)
% What the MathWorks installer already set up (from installer.managed).
import agentSetup.internal.util.*
if isempty(m.dirs), return; end
printInfo("The MathWorks installer already set up skills on this computer:");
printKV("  Skill folders", strjoin("~/" + m.dirs + "/skills", ", "));
printKV("  Skill groups", strjoin(m.groups, ", "));
if useInstaller
    printInfo("Setup runs its configure again in step 6, with your chosen skill groups.");
else
    printInfo(agentText + " only: setup leaves these to the installer.");
end
end

function v = versionOf(map, repo)
% The version of repo in a map from installer.readInstalled or latestReleases ("" if none).
if isKey(map, char(repo)), v = string(map(char(repo))); else, v = ""; end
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

function row = testRow(ok, name, detail)
import agentSetup.internal.util.*
row = [ternary(ok, "PASS", "FAIL"), string(name), string(detail)];
end

function s = indent(txt)
s = strjoin("    " + splitlines(strtrim(string(txt))), newline);
end
