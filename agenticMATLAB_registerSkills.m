function varargout = agenticMATLAB_registerSkills(opts)
%AGENTICMATLAB_REGISTERSKILLS  Choose the skill groups of your toolkits and set them up for your coding agents.
%
%   agenticMATLAB_registerSkills()                                   % asks: all projects, or this project
%   agenticMATLAB_registerSkills(Scope="user")                       % all projects
%   agenticMATLAB_registerSkills(Scope="project")                    % the current folder's project
%   agenticMATLAB_registerSkills(Scope="project", ProjectFolder=f)   % that project only
%   agenticMATLAB_registerSkills(SkillGroups=["matlab-core","radar"])   % no window: exactly these groups
%   agenticMATLAB_registerSkills(Choose=false)                       % no window: the same groups as last time
%   agenticMATLAB_registerSkills(Toolkits=["matk","satk"])           % change the toolkits too
%   r = agenticMATLAB_registerSkills(...)                            % also returns what was set up
%                                                                    % (nothing is returned otherwise)
%
%   AGENTICMATLAB_SETUP runs this for you with your saved choices. Run it yourself
%   whenever you want to change your skills. It reads the installed toolkits only:
%   to update them, run AGENTICMATLAB_SETUP.
%     0  Without a Scope, asks whether to register the skills for all projects (user
%        level) or for the project in the current folder (project level). Without the
%        MATLAB desktop, it uses user level.
%     1  Opens the skills window so you can choose the groups, and saves them in
%        chosenMatlabSkills.md (see "Skills lists" below). Cancel stops here:
%        nothing is changed.
%     2  Removes the skill links (and copies) that older versions of these scripts
%        made in .agents/skills, .claude/skills and .cursor/skills. Only links that
%        point into the toolkits, and copies marked .copied-by-setup, are removed.
%     3  Claude Code, Codex, GitHub Copilot and OpenCode: runs the MathWorks Agentic Toolkit
%        Installer's "configure" for your toolkits (see Toolkits below), with the
%        required groups plus your chosen groups. The
%        installer sets up every one of these agents it finds on this computer: it
%        copies the skills into ~/.claude/skills, ~/.codex/skills,
%        ~/.copilot/skills and OpenCode's skills folder (each marked .mathworks-managed) and registers the MCP
%        servers the toolkits need. Agents you install later are set up the next time this runs.
%     4  Cursor (not supported by the installer yet), when it is found on this
%        computer: copies the same skills into ~/.cursor/skills, each marked with an
%        empty .mathworks-managed file, exactly as the installer marks its own
%        copies. So when the installer supports Cursor, its configure deletes and
%        replaces these copies itself, and this step is skipped. Like the installer,
%        it skips Cursor when Cursor is not installed; run this again after you
%        install it. Copies marked .matlab-customInstaller-managed by older versions
%        are deleted too.
%
%   Every run applies the full set (required groups + chosen groups) from scratch, the
%   same way the installer does: the marked copies are deleted and copied again from
%   the installed toolkits, so toolkit updates, new skills and groups you turned off
%   all take effect. Do not edit these copies. Skill folders without a marker are
%   never changed.
%
%   Scope="user"     in your home folder, for every project, from your main list
%                    ~/.agents/chosenMatlabSkills.md
%   Scope="project"  in the project folder (<project>/.claude/skills, .codex/skills,
%                    .github/skills for Copilot, .cursor/skills), for the extra groups in
%                    <project>/.agents/chosenMatlabSkills.md. As the installer does, the
%                    project gets the required groups plus those extra groups, even
%                    though the required groups are also set up for all projects. Cursor gets the
%                    same set.
%
%     5  Grok Build CLI (xAI's "grok", not supported by the installer either), when
%        it is found: the same marked copies in ~/.grok/skills (or <project>/.grok/skills).
%     6  Devin CLI or Devin Desktop (not supported by the installer either), when it
%        is found: the same marked copies in ~/.config/devin/skills (Windows:
%        %APPDATA%\devin\skills), or <project>/.devin/skills.
%
%   For all projects, the MCP servers of Cursor, Grok Build and Devin are brought in line
%   with the toolkits too.
%
%   After agenticMATLAB_setup(..., Agents="Cursor"), "GrokBuild" or "Devin", only Cursor, Grok
%   Build and Devin are set up (each one found): the installer's "configure" is not run.
%
%   Remembered choices: the toolkits and skill groups you chose last time are selected
%   again. They come from what the MathWorks installer saved (its state.yaml), so changes
%   made with the installer itself are picked up; a line says what changed. When the
%   installer has nothing saved (only Cursor, Grok Build or Devin on this computer), they
%   come from chosenMatlabSkills.md.
%
%   Skills lists: chosenMatlabSkills.md shows your choices, one table per toolkit with a
%   Use column (Yes / No) per skill group, the releases, and in the main list a change
%   history (new releases, groups and skills). It is written by every run: change the
%   groups in the window or with SkillGroups, not in the file. A project list builds on
%   the main list: its groups are shown ticked and locked, and you tick extra groups for
%   the project. With Source="github", if a newer toolkit release is out, it offers to run
%   AGENTICMATLAB_SETUP instead. GitHub allows 60 unauthenticated API requests per hour;
%   one GitHub read uses 4.
%
%   When Claude Code or Codex skills are set up as well as Cursor's, a note says the
%   skills might appear twice in Cursor, which can also load .claude/skills and
%   .codex/skills. Devin loads Claude Code's, Cursor's, Codex's and Copilot's skills
%   too: a note gives the read_config_from setting that turns that off.
%
%   What the Command Window shows is also saved, one file per run, in
%   ~/.matlab-agentic-setup/logs.
%
%   Name-Value options:
%     Scope               "user" | "project". Default: ask (user level without the
%                         MATLAB desktop).
%     ProjectFolder       The project for Scope="project". Default: the current folder.
%     SkillGroups         The skill groups to set up, without the window: exactly these, plus
%                         the required ones. [] is the required groups only. A name that
%                         several of the toolkits have (such as "control-systems") counts
%                         for all of them, as in the MathWorks installer. With
%                         Scope="project", the project's extra groups.
%     Choose              true: open the skills window first (default when the MATLAB
%                         desktop is running). false: use the remembered choices.
%     Toolkits            "matk" (MATLAB), "satk" (Simulink), "patk" or "polyspace", an array
%                         of these, or "all". Default: the toolkits chosen last time. For
%                         all projects the choice is remembered; with Scope="project" it
%                         counts for this run only.
%     Source              "local" (default): the installed toolkits; GitHub is asked only
%                         when a toolkit's local files are missing.
%                         "github": the latest releases on GitHub.
%     ReplaceSkillCopies  true: a folder in the Cursor skills folder with the same name
%                         as a MATLAB skill, but without the marker, is moved to
%                         skills-backup/<time>/ and replaced. false: it is left alone.
%                         Default: true.
%     ShowBanner          Print the title banner. Default: true.
%     AgentFolders        Extra folders that hold the agents' commands (claude, codex,
%                         copilot, cursor, grok, devin), for agents that are not on the
%                         system PATH, for example agents a company portal manages.
%                         Searched first, and put in front of the PATH the MathWorks
%                         installer runs with. Saved, so later runs (and
%                         agenticMATLAB_setup) use them too; [] clears them. Without
%                         it, only the usual install folders and the PATH are searched.
%                         Default: the saved folders.
%
%   See also AGENTICMATLAB_SETUP.

arguments
    opts.Scope (1,1) string {mustBeMember(opts.Scope, ["", "user", "project"])} = ""
    opts.ProjectFolder (1,1) string = string(pwd)
    opts.Choose (1,1) logical = usejava("desktop")
    opts.Source (1,1) string {mustBeMember(opts.Source, ["github", "local"])} = "local"
    opts.ReplaceSkillCopies (1,1) logical = true
    opts.ShowBanner (1,1) logical = true
    opts.AgentFolders (1,:) string {mustBeFolder} = agentSetup.internal.agentFolders()
    opts.SkillGroups (1,:) string = string(missing)   % missing: not given
    opts.Toolkits (1,:) string = strings(1, 0)          % default: the remembered ones
end

% Returns nothing unless an output is asked for (r = agenticMATLAB_registerSkills(...)).
stopLog = agentSetup.internal.logs.start("agenticMATLAB_registerSkills");   % [] when setup runs this
stopWarnings = agentSetup.internal.logs.collectWarnings();   % [] too: setup shows them all at its end
try
    result = registerSkills(opts);
    if ~isempty(stopWarnings) && result.chosen, printEnd(result); end
catch err
    if ~isempty(stopWarnings) && ~isempty(agentSetup.internal.logs.warnings()), agentSetup.internal.logs.printWarnings(); end
    if ~isempty(stopLog), agentSetup.internal.logs.addError(err); end
    rethrow(err);
end
if nargout > 0, varargout{1} = result; end
end

function printEnd(result)
% Last: how each agent ended up, and every warning of the run.
import agentSetup.internal.*
import agentSetup.internal.util.*
line = repmat('=', 1, 78);
fprintf("\n%s\n  Result\n%s\n", line, line);
agent.printResults(agent.results(result, savedMode() == "all"));
logs.printWarnings();
fprintf("%s\n\n", line);
end

function result = registerSkills(opts)
% The work of agenticMATLAB_registerSkills; see its help.
import agentSetup.internal.*
import agentSetup.internal.util.*

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("agenticMATLAB_registerSkills:oldRelease", "agenticMATLAB_registerSkills needs MATLAB R2023a or later. This is R%s.", version("-release"));
end

agentFolders(opts.AgentFolders);                 % saved for later runs
if isempty(opts.Toolkits), opts.Toolkits = toolkit.remembered(); end
toolkit.chosen(opts.Toolkits);                   % for everything called from here
if ~any(ismissing(opts.SkillGroups)), opts.Choose = false; end
oldMarkers = legacy.oldSkillMarker();             % marker of older versions of these scripts
listName = "chosenMatlabSkills.md";
home = homeFolder();
mainList = fullfile(home, ".agents", listName);
useInstaller = savedMode() == "all";
setupName = "agenticMATLAB_setup";
if opts.Scope == ""
    opts.Scope = askScope(opts.ProjectFolder, opts.Choose);
    if opts.Scope == ""
        printInfo("Cancelled: nothing was registered or removed.");
        result = emptyResult("", agent.list(), "");
        return
    end
end
if opts.Scope == "user"
    root = home;
    where = "all projects";
    lists = mainList;
else
    if ~isfolder(opts.ProjectFolder)
        error("registerSkills:noProject", "Project folder not found: %s", opts.ProjectFolder);
    end
    root = string(javaCanonical(opts.ProjectFolder));
    where = "project " + root;
    lists = [mainList, fullfile(root, ".agents", listName)];
end

if opts.ShowBanner
    printBanner("Register " + strjoin([toolkit.list().product], " / ") + " skills for your coding agents");
end
printKV("Toolkits", strjoin([toolkit.list().name], ", "));
printKV("Scope", opts.Scope + " (" + where + ")");
agents = agent.list();                           % the agents set up here, not by the installer
names = strjoin([agents.Name], " and ");
found = arrayfun(@(a) a.locate() ~= "", agents);
if ~isempty(agentFolders())
    printKV("Agent folders", strjoin(agentFolders(), pathsep) + "  (AgentFolders: searched first)");
end
printKV("Agents", ternary(useInstaller, ...
    "every agent found: Claude Code, Codex, GitHub Copilot, OpenCode (via the MathWorks installer), " + names, ...
    names + " only (as set up by agenticMATLAB_setup with Agents=""Cursor"")"));
for k = 1:numel(agents)
    printKV(agents(k).Product, ternary(found(k), "found", "not found: skipped"));
end
result = emptyResult(opts.Scope, agents, root);
polyspaceInfo = polyspace.findInstall();
fromSetup = ~opts.ShowBanner;                    % agenticMATLAB_setup did these in its own steps
if any(toolkit.chosen() == "patk") && ~fromSetup, polyspace.report(polyspaceInfo, useInstaller); end
for kit = toolkit.list()
    if ~isfolder(fullfile(catalog.toolkitsRoot(), kit.repo))
        printWarn("The " + kit.name + " is not installed. Run agenticMATLAB_setup: it downloads it.");
    end
end

% ---------------------------------------------------------------- choose
chosen = skills.choose(Scope=opts.Scope, ProjectFolder=opts.ProjectFolder, Choose=opts.Choose, ...
    Source=opts.Source, SkillGroups=opts.SkillGroups);
if chosen.ranSetup
    printInfo("Setup ran instead (a toolkit needed installing or updating). It sets up the");
    printInfo("skills when it finishes; otherwise run this again.");
    return
elseif ~chosen.saved
    printInfo("Cancelled in the skills window: nothing was registered or removed.");
    return
end
fprintf("\n%s\n  Register the skills: %s\n%s\n", repmat('-', 1, 78), where, repmat('-', 1, 78));
toolkitsRoot = catalog.toolkitsRoot();
if toolkitsRoot == ""
    printWarn("The Agentic Toolkits are not installed. Run agenticMATLAB_setup first.");
    return
end
printKV("Installed toolkits", toolkitsRoot);
result.chosen = true;

% ---------------------------------------------------------------- what to set up
fprintf("\n");
core = skills.coreRows(toolkitsRoot);
wanted = core;
for k = 1:numel(lists)              % main list; at project scope also the project's own extras
    if isfile(lists(k))
        wanted = [wanted; skills.readYesRows(lists(k), toolkitsRoot, setupName, k > 1, false)]; %#ok<AGROW>
    end
end
wanted = skills.uniqueRows(wanted);
groups = unique(wanted(:, 2), "stable").';
printOK(sprintf("%d group%s (required groups included): %d skill%s.", numel(groups), plural(numel(groups)), ...
    size(wanted, 1), plural(size(wanted, 1))));

% ---------------------------------------------------------------- 1 older setups
legacy.cleanUpOldSetup(fullfile(root, [".agents", ".claude", ".cursor"], "skills"), toolkitsRoot);

% What goes into the target folders. User scope: everything wanted. Project scope:
% the required groups plus the project's own extra groups, the same set the installer's
% configure copies into a project (it always adds the required groups there, even when
% they are already set up for all projects). Cursor gets the same set on purpose, to
% match the installer: when the installer stops adding the required groups to projects,
% make Cursor skip the skills already in ~/.cursor/skills again.
instGroups = groups;
agentWanted = wanted;
if opts.Scope == "project"
    extras = strings(0, 3);
    if isfile(lists(end)), extras = skills.readYesRows(lists(end), toolkitsRoot, setupName, true, true); end
    instGroups = unique([unique(core(:, 2), "stable").', extras(:, 2).'], "stable");
    agentWanted = skills.uniqueRows([core; extras]);
end

% ---------------------------------------------------------------- 2 installer agents
if useInstaller
    result.installer = installer.configure(instGroups, opts.Scope, root);
else
    fprintf("\n");
    printInfo(names + " only: the MathWorks installer's configure is not run.");
end

% ---------------------------------------------------------------- 3 the other agents
% Not set up by the installer: the same marked copies the installer makes, in each
% agent's own skills folder.
for k = 1:numel(agents)
    a = agents(k);
    if found(k) && contains(result.installer, a.Name)
        fprintf("\n  %s\n", a.Name);
        printOK("Set up by the MathWorks installer's configure above: nothing to copy here.");
    elseif found(k)
        result.(a.Key) = skills.syncMarkedCopies(a.skillsFolder(root), agentWanted, toolkitsRoot, oldMarkers, ...
            opts.ReplaceSkillCopies, a.Name);
        if opts.Scope == "user"                  % MCP servers are for all projects only
            if ~fromSetup, syncMatlabServer(a, home); end
            polyspace.syncServer(a, home, polyspaceInfo, true);
        end
    else
        fprintf("\n  %s\n", a.Name);
        printInfo(a.Product + " not found: skipped, the same way the installer skips agents it does not find.");
    end
end

if opts.Scope == "project" && isfolder(fullfile(root, ".git"))
    printInfo("Git repo: these skill folders are copies that agenticMATLAB_registerSkills replaces on every run.");
    printInfo("Consider adding " + strjoin([agents.Folder, ".claude", ".codex"] + "/skills/", ", ") + ...
        " and .github/skills/ to .gitignore.");
end
for k = find(found)
    agents(k).remind(home);
end
fprintf("\n");
printInfo("Skills load when your coding agent starts a new session.");
result.skills = agentWanted;
end

function syncMatlabServer(a, home)
% Bring the agent's MATLAB MCP server in line with the toolkits of this run.
import agentSetup.internal.*
import agentSetup.internal.util.*
[outcome, msg, args] = toolkit.syncMatlabServer(a, home);
switch outcome
    case {"added", "updated", "removed"}
        printOK("MCP server 'matlab' " + outcome + ternary(outcome == "added", " to ", " in ") + a.McpFileName + "." + msg);
    case "failed"
        printWarn(msg);
        storage = string(fileparts(catalog.toolkitsRoot()));
        a.printManualEntry(a.mcpFile(home), "matlab", fullfile(storage, "bin", platform.detect().serverName), args);
end
end

function result = emptyResult(scope, agents, root)
% What agenticMATLAB_registerSkills returns before anything is set up: for each agent its
% skills folder (<key>Folder) and the counts of skills set up (<key>).
import agentSetup.internal.util.*
result = struct("scope", scope, "skills", strings(0, 3), "installer", "", "chosen", false);
for a = agents
    result.(a.Key + "Folder") = ternary(root == "", "", a.skillsFolder(root));
    result.(a.Key) = struct("removed", 0, "copied", 0, "skipped", 0, "replaced", 0);
end
end

function scope = askScope(projectFolder, canAsk)
% Ask whether to register the skills for all projects (user level) or for one
% project (project level, the given folder). "" when cancelled. Without the
% MATLAB desktop (or with Choose=false), user level.
import agentSetup.internal.util.*
if ~canAsk || ~usejava("desktop")
    scope = "user";
    printInfo("Scope not given: registering user-level skills (all projects).");
    return
end
project = string(javaCanonical(projectFolder));
fig = uifigure("Name", "Register MATLAB and Simulink skills", "Tag", "agenticMATLAB_registerSkills.scope", ...
    "Position", [100 100 560 250]);
movegui(fig, "center");
fig.CloseRequestFcn = @(f, ~) done(f, "");
g = uigridlayout(fig, [3 1], "RowHeight", {"fit", "1x", "fit"});
uilabel(g, "Text", "Where should the skills be registered?", "FontWeight", "bold", "FontSize", 14);
bg = uibuttongroup(g, "BorderType", "none");
bg.Layout.Row = 2;
userBtn = uiradiobutton(bg, "Text", "User level: all projects you work on on this computer", ...
    "Position", [10 95 520 22], "Value", true, "Tag", "user");
uiradiobutton(bg, "Text", "Project level: only the project in this folder", ...
    "Position", [10 55 520 22], "Tag", "project");
uilabel(bg, "Text", project, "Position", [32 30 500 22], "FontColor", [0.4 0.4 0.4], ...
    "Tooltip", project, "Tag", "projectFolder");
bar = uigridlayout(g, [1 3], "ColumnWidth", {"1x", "fit", "fit"}, "Padding", [0 0 0 0]);
uilabel(bar, "Text", "");
uibutton(bar, "Text", "Cancel", "ButtonPushedFcn", @(~, ~) done(fig, ""));
uibutton(bar, "Text", "Continue", "FontWeight", "bold", "Tag", "continue", ...
    "ButtonPushedFcn", @(~, ~) done(fig, ternary(userBtn.Value, "user", "project")));
fig.UserData = "";
uiwait(fig);
scope = "";
if isvalid(fig)
    scope = string(fig.UserData);
    delete(fig);
end
printInfo("Scope: " + ternary(scope == "", "(cancelled)", scope));
end

function done(fig, how)
fig.UserData = how;
uiresume(fig);
end
