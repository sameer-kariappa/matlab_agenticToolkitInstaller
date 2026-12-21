function varargout = registerMatlabSkills(opts)
%REGISTERMATLABSKILLS  Choose your MATLAB / Simulink skill groups and set them up for your coding agents.
%
%   registerMatlabSkills()                                   % asks: all projects, or this project
%   registerMatlabSkills(Scope="user")                       % all projects
%   registerMatlabSkills(Scope="project")                    % the current folder's project
%   registerMatlabSkills(Scope="project", ProjectFolder=f)   % that project only
%   registerMatlabSkills(Choose=false)                       % no window: use the saved choices
%   r = registerMatlabSkills(...)                            % also returns what was set up
%                                                            % (nothing is returned otherwise)
%
%   SETUPMATLABAGENTS runs this for you with your saved choices. Run it yourself
%   whenever you want to change your skills. It reads the installed toolkits only:
%   to update them, run SETUPMATLABAGENTS.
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
%        Installer's "configure" for the MATLAB and Simulink toolkits (and Polyspace
%        only with IncludePolyspace=true), with the required groups plus your chosen groups. The
%        installer sets up every one of these agents it finds on this computer: it
%        copies the skills into ~/.claude/skills, ~/.codex/skills,
%        ~/.copilot/skills and OpenCode's skills folder (each marked .mathworks-managed) and registers the MATLAB
%        MCP server. Agents you install later are set up the next time this runs.
%        When no skill group is chosen at all (no Simulink and nothing ticked),
%        configure is not run: it would add model-based-design-core anyway. Those
%        agents then keep their current skills and MCP entry.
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
%   After setupMatlabAgents("Cursor"), ("GrokBuild") or ("Devin"), only Cursor, Grok
%   Build and Devin are set up (each one found): the installer's "configure" is not run.
%
%   Skills lists: chosenMatlabSkills.md keeps your choices, one table per toolkit
%   with a Use column (Yes / No) per skill group, the releases, and in the main list
%   a change history (new releases, groups and skills). A project list builds on the
%   main list: its groups are shown ticked and locked, and you tick extra groups for
%   the project. To edit the list by hand instead of in the window, set Use, then run
%   registerMatlabSkills(Choose=false). With Source="github", if a newer toolkit
%   release is out, it offers to run SETUPMATLABAGENTS instead. GitHub allows 60
%   unauthenticated API requests per hour; one GitHub read uses 4.
%
%   When Claude Code or Codex skills are set up as well as Cursor's, a note says the
%   skills might appear twice in Cursor, which can also load .claude/skills and
%   .codex/skills. Devin loads Claude Code's, Cursor's, Codex's and Copilot's skills
%   too: a note gives the read_config_from setting that turns that off.
%
%   Name-Value options:
%     Scope               "user" | "project". Default: ask (user level without the
%                         MATLAB desktop).
%     ProjectFolder       The project for Scope="project". Default: the current folder.
%     Choose              true: open the skills window first (default when the MATLAB
%                         desktop is running). false: use the choices already saved.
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
%                         setupMatlabAgents) use them too; [] clears them. Without
%                         it, only the usual install folders and the PATH are searched.
%                         Default: the saved folders.
%     IncludePolyspace    true: also set up the Polyspace Agentic Toolkit (MCP server and
%                         skills) in every agent. Asks first, then warns when Polyspace
%                         is not found on this computer. Its skill groups are added to
%                         the window. Saved for later runs. false: remove it again.
%                         Default: the saved choice, or false.
%
%   See also SETUPMATLABAGENTS.

arguments
    opts.Scope (1,1) string {mustBeMember(opts.Scope, ["", "user", "project"])} = ""
    opts.ProjectFolder (1,1) string = string(pwd)
    opts.Choose (1,1) logical = usejava("desktop")
    opts.Source (1,1) string {mustBeMember(opts.Source, ["github", "local"])} = "local"
    opts.ReplaceSkillCopies (1,1) logical = true
    opts.ShowBanner (1,1) logical = true
    opts.AgentFolders (1,:) string {mustBeFolder} = agentSetup.internal.agentFolders()
    opts.IncludePolyspace (1,1) logical = agentSetup.internal.polyspace.saved()
end

% Returns nothing unless an output is asked for (r = registerMatlabSkills(...)).
result = registerSkills(opts);
if nargout > 0, varargout{1} = result; end
end

function result = registerSkills(opts)
% The work of registerMatlabSkills; see its help.
import agentSetup.internal.*
import agentSetup.internal.util.*

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("registerMatlabSkills:oldRelease", "registerMatlabSkills needs MATLAB R2023a or later. This is R%s.", version("-release"));
end

agentFolders(opts.AgentFolders);                 % saved for later runs
oldMarkers = legacy.oldSkillMarker();             % marker of older versions of these scripts
listName = "chosenMatlabSkills.md";
home = homeFolder();
mainList = fullfile(home, ".agents", listName);
useInstaller = savedMode() == "all";
setupName = "setupMatlabAgents";
if opts.Scope == ""
    opts.Scope = askScope(opts.ProjectFolder, opts.Choose);
    if opts.Scope == ""
        printWarn("Cancelled: nothing was registered or removed.");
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
    printBanner("Register MATLAB / Simulink skills for your coding agents");
end
printKV("Scope", opts.Scope + " (" + where + ")");
agents = agent.list();                           % the agents set up here, not by the installer
names = strjoin([agents.Name], " and ");
found = arrayfun(@(a) a.locate() ~= "", agents);
if ~isempty(agentFolders())
    printKV("Agent folders", strjoin(agentFolders(), pathsep) + "  (AgentFolders: searched first)");
end
printKV("Agents", ternary(useInstaller, ...
    "every agent found: Claude Code, Codex, GitHub Copilot, OpenCode (via the MathWorks installer), " + names, ...
    names + " only (as set up by setupMatlabAgents(""" + strjoin([agents.Arg], """) or (""") + """))"));
for k = 1:numel(agents)
    printKV(agents(k).Product, ternary(found(k), "found", "not found: skipped (install it, then run this again)"));
end
result = emptyResult(opts.Scope, agents, root);
hadPolyspace = polyspace.saved();
polyspaceInfo = polyspace.findInstall();
if polyspace.ask(opts.IncludePolyspace)
    if opts.ShowBanner, polyspace.report(polyspaceInfo, useInstaller); end   % setupMatlabAgents did it in step 2
    if ~polyspace.included()
        printWarn("The Polyspace toolkit is not installed. Run setupMatlabAgents(IncludePolyspace=true): the");
        printWarn("MathWorks installer (v0.5.0 or later) downloads it.");
    end
elseif hadPolyspace && opts.Scope == "project"
    printInfo("Polyspace is turned off. To remove it for all projects too, run registerMatlabSkills(Scope=""user"").");
end

% ---------------------------------------------------------------- choose
chosen = skills.choose(Scope=opts.Scope, ProjectFolder=opts.ProjectFolder, Choose=opts.Choose, ...
    Source=opts.Source);
if chosen.ranSetup
    printInfo("Setup ran instead (a toolkit needed installing or updating). It sets up the");
    printInfo("skills when it finishes; otherwise run this again.");
    return
elseif ~chosen.saved
    printWarn("Cancelled in the skills window: nothing was registered or removed.");
    return
end
result.chosen = true;

fprintf("\n%s\n  Register the skills: %s\n%s\n", repmat('-', 1, 78), where, repmat('-', 1, 78));
toolkitsRoot = catalog.toolkitsRoot();
if toolkitsRoot == ""
    printWarn("The MATLAB / Simulink Agentic Toolkits are not installed. Run setupMatlabAgents first.");
    return
end
printKV("Installed toolkits", toolkitsRoot);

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
if useInstaller && isempty(instGroups)
    % With no skill group, the installer's configure still adds its required group
    % (model-based-design-core), even without Simulink. So it is not run at all.
    fprintf("\n  MathWorks Agentic Toolkit Installer: configure\n");
    printWarn("No skill groups chosen: the installer's configure was not run, because it would add");
    printWarn("the Model-Based Design Core skills anyway. Claude Code, Codex, GitHub Copilot and OpenCode keep");
    printWarn("their current skills and MATLAB MCP server entry (none, on a first setup). Choose at");
    printWarn("least one skill group with registerMatlabSkills to set them up.");
    result.installer = "not run: no skill groups chosen";
elseif useInstaller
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
        polyspace.syncServer(a, home, polyspaceInfo, opts.Scope == "user");
    else
        fprintf("\n  %s\n", a.Name);
        printInfo(a.Product + " not found: skipped, the same way the installer skips agents it does not find.");
    end
end

if opts.Scope == "project" && isfolder(fullfile(root, ".git"))
    printInfo("Git repo: these skill folders are copies that registerMatlabSkills replaces on every run.");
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

function result = emptyResult(scope, agents, root)
% What registerMatlabSkills returns before anything is set up: for each agent its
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
fig = uifigure("Name", "Register MATLAB and Simulink skills", "Tag", "registerMatlabSkills.scope", ...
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

%% ======================================================================
%% Agents
%% ======================================================================

%% ======================================================================
%% Skills list
%% ======================================================================
