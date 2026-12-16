function varargout = chooseMatlabSkills(opts)
%CHOOSEMATLABSKILLS  Choose the MATK/SATK skill groups for your coding agents (saved in chosenMatlabSkills.md).
%
%   chooseMatlabSkills()                        % your main list: ~/.agents/chosenMatlabSkills.md
%   chooseMatlabSkills(Scope="project")         % extra groups for the current folder's project
%   chooseMatlabSkills(Source="github")         % compare with the latest releases on GitHub
%   chooseMatlabSkills(Choose=false)            % refresh only, no checkbox window
%   info = chooseMatlabSkills(...)              % info.saved: false if the window was cancelled
%
%   Usually run for you by REGISTERMATLABSKILLS, which then sets up the chosen groups
%   (plus the required groups) for your coding agents: through the MathWorks installer for
%   Claude Code, Codex and GitHub Copilot, and as marked copies in .cursor/skills for
%   Cursor.
%
%   One list per scope, in the cross-agent .agents folder:
%     main list     ~/.agents/chosenMatlabSkills.md            (all projects)
%     project list  <project>/.agents/chosenMatlabSkills.md    (one project)
%   A project list builds on the main list: groups that are Yes in the main list are
%   shown ticked and locked ("Yes (main list)"), and you tick extra groups for that
%   project. Only the extras are the project's own, so later changes to the main
%   list carry through to every project. (A project cannot turn off a main-list
%   group: the agents always load the user-level skills as well.)
%   Lists from older versions (claudeMatlabSkills.md, cursorMatlabSkills.md) are
%   merged into chosenMatlabSkills.md the first time: a group is Yes if it was Yes
%   in any of them.
%
%   What it does:
%     1  Reads the Yes/No group choices already in the list, so they survive
%        the update, and the skill names it listed (to report what changed).
%     2  For the MATLAB Agentic Toolkit (MATK) and the Simulink Agentic Toolkit (SATK),
%        reads the installed toolkit on this computer (Source="local", the default):
%          - its version, from the installer's state.yaml,
%          - its manifest.yaml (skill group names, required groups),
%          - every skills-catalog/<group>/<skill>/SKILL.md.
%        GitHub is asked only when a toolkit's local files are missing. It does not
%        check for updates: SETUPMATLABAGENTS does that.
%        Source="github" instead reads the latest release on GitHub.
%     3  With Source="github" only: compares the latest release with the installed
%        version. If a toolkit is not installed or a newer release is out, it says
%        so and offers to run SETUPMATLABAGENTS, which comes back here when it
%        finishes.
%     4  Opens a window with one checkbox per skill group (a section per toolkit),
%        listing the skills in each group. Groups already set to Yes start
%        ticked. The main button keeps the ticked groups as Yes and the others
%        as No; Cancel (or closing the window) keeps the choices as they were.
%     5  Writes chosenMatlabSkills.md:
%          - a release table (release, installed, status),
%          - the required groups (those the toolkit marks required, such as
%            model-based-design-core), marked "Yes (global)" because the setup
%            scripts add them for every project,
%          - one table per toolkit: one row per skill group, listing the skills
%            in it, with a Use column (Yes / No) for the whole group. You can
%            still edit this column by hand instead of using the window.
%          - in the main list, a "Change history" section at the bottom (newest
%            first): an entry is added when a new MATK or SATK release appears, or
%            when skill groups or skills were added or removed since the last
%            update.
%
%   Name-Value options:
%     Scope          "user" (default: the main list) | "project"
%     ProjectFolder  The project for Scope="project". Default: the current folder.
%     Source         "local" (default): the installed toolkits. "github": the latest
%                    releases on GitHub.
%     Choose         true: open the checkbox window (default when the MATLAB
%                    desktop is running). false: keep the choices in the file.
%     ActionLabel    Label of the window's main button. When given (REGISTERMATLABSKILLS
%                    uses "Register these skills"), the button is always enabled.
%                    Default: "Save selections", enabled once something changes.
%
%   GitHub allows 60 unauthenticated API requests per hour; one GitHub read uses 4.
%
%   See also REGISTERMATLABSKILLS, SETUPMATLABAGENTS.

arguments
    opts.Scope (1,1) string {mustBeMember(opts.Scope, ["user", "project"])} = "user"
    opts.ProjectFolder (1,1) string = string(pwd)
    opts.Source (1,1) string {mustBeMember(opts.Source, ["github", "local"])} = "local"
    opts.Choose (1,1) logical = usejava("desktop")
    opts.ActionLabel (1,1) string = ""
end

% Returns nothing unless an output is asked for (info = chooseMatlabSkills(...)).
info = chooseSkills(opts);
if nargout > 0, varargout{1} = info; end
end

function info = chooseSkills(opts)
% The work of chooseMatlabSkills; see its help.
import agentSetup.internal.*
import agentSetup.internal.util.*

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("chooseMatlabSkills:oldRelease", "chooseMatlabSkills needs MATLAB R2023a or later. This is R%s.", version("-release"));
end

agentDir = ".agents";                  % lists live in <home or project>/.agents
listName = "chosenMatlabSkills.md";
home = homeFolder();
mainFile = fullfile(home, agentDir, listName);
here = string(fileparts(mfilename("fullpath")));
legacy.mergeOldLists(mainFile, [fullfile(home, ".claude", "claudeMatlabSkills.md"), ...
    fullfile(home, ".agents", "cursorMatlabSkills.md"), fullfile(here, "claudeMatlabSkills.md"), ...
    fullfile(here, "forCursor", "cursorMatlabSkills.md")]);
[setupAgents, setupName] = agentsForSetup(home);   % setupMatlabAgents() or setupMatlabAgents("Cursor")
isProject = opts.Scope == "project";
if isProject
    if ~isfolder(opts.ProjectFolder)
        error("chooseSkills:noProject", "Project folder not found: %s", opts.ProjectFolder);
    end
    project = string(char(java.io.File(char(opts.ProjectFolder)).getCanonicalPath()));
    skillsFile = fullfile(project, agentDir, listName);
    [~, projectName] = fileparts(project);
    legacy.mergeOldLists(skillsFile, [fullfile(project, ".claude", "claudeMatlabSkills.md"), ...
        fullfile(project, ".agents", "cursorMatlabSkills.md")]);
else
    skillsFile = mainFile;
    projectName = "";
end
info = struct("saved", false, "ranSetup", false, "list", skillsFile, "mainList", mainFile, "releases", []);

printBanner(ternary(isProject, "Choose extra skill groups for project " + projectName, ...
    "Choose your MATK / SATK skill groups"));
printKV("Skills list", skillsFile + ternary(isProject, " (builds on the main list)", ""));
if isProject, printKV("Main list", mainFile); end
printKV("Source", opts.Source);
if catalog.toolkitsRoot() == ""
    fprintf("\n");
    printWarn("The MATLAB / Simulink Agentic Toolkits are not installed on this computer.");
    printWarn("Run setupMatlabAgents first: registerMatlabSkills sets up skills from the installed toolkits.");
end

kits = struct( ...
    "short", {"MATK", "SATK"}, ...
    "name",  {"MATLAB Agentic Toolkit", "Simulink Agentic Toolkit"}, ...
    "repo",  {"matlab-agentic-toolkit", "simulink-agentic-toolkit"});

%% ---------------------------------------------------------------- 1. Current choices
printStep(1, "Read the current choices");
[choices, oldSkills, old] = skills.readChoices(skillsFile);
base = containers.Map();               % main-list Yes groups: locked in a project list
if isProject
    for key = string(keys(choices))    % main-list groups are re-read below, not the project's own
        if choices(key) == "Main", remove(choices, key); end
    end
    mainChoices = skills.readChoices(mainFile);
    for key = string(keys(mainChoices))
        if mainChoices(key) == "Yes", base(key) = "Yes"; end
    end
    if ~isfile(mainFile)
        printWarn("No main list yet: run registerMatlabSkills first to choose groups for all projects.");
    end
    printKV("From the main list", sprintf("%d group%s (always included)", base.Count, plural(base.Count)));
end
if choices.Count == 0
    printInfo(ternary(isProject, "No project list yet: no extra groups.", ...
        "No existing list (or no choices in it): every group starts as No."));
else
    nYesOld = sum(strcmpi(string(values(choices)), "yes"));
    printOK(sprintf("Read %d group choice%s (%d set to Yes%s).", choices.Count, plural(choices.Count), nYesOld, ...
        ternary(isProject, " as extras", "")));
end

%% ---------------------------------------------------------------- 2. Releases + skills
printStep(2, ternary(opts.Source == "local", "Read the installed toolkits and their skills", ...
    "Get the latest releases and their skills"));
toolkitsRoot = catalog.toolkitsRoot();
printKV("Installed toolkits", ternary(toolkitsRoot == "", "(not found)", toolkitsRoot));
installed = catalog.installedVersions(toolkitsRoot);
useLocal = opts.Source == "local";
for k = 1:numel(kits)
    fprintf("\n  %s (%s)\n", kits(k).name, kits(k).short);
    kit = kits(k);
    kit.installed = "";
    if isKey(installed, kit.repo), kit.installed = installed(kit.repo); end
    if useLocal && catalog.hasLocal(kit, toolkitsRoot)
        kit = catalog.readLocal(kit, toolkitsRoot);
    else
        if useLocal
            printInfo("Not installed on this computer: reading the latest release on GitHub instead.");
        end
        try
            kit = catalog.fetchLatest(kit);
        catch err
            printWarn("GitHub request failed: " + err.message);
            printInfo("Falling back to the installed copy.");
            kit = catalog.readLocal(kit, toolkitsRoot);
        end
    end
    printKV("    Release", kit.tag);
    if kit.date ~= "", printKV("    Released", kit.date); end
    printKV("    Installed", ternary(kit.installed == "", "(not installed)", kit.installed));
    printKV("    Skills", sprintf("%d in %d groups", size(kit.skills, 1), numel(kit.groups)));
    kitsOut(k) = kit; %#ok<AGROW>
end
kits = kitsOut;

%% ---------------------------------------------------------------- 3. Compare
printStep(3, ternary(useLocal, "Installed versions", "Compare with the installed versions"));
for k = 1:numel(kits)
    kits(k).status = catalog.releaseStatus(kits(k));
    printKV(kits(k).short, kits(k).status);
end
needSetup = startsWith([kits.status], ["Not installed", "Update available"]);
if any(needSetup) && ~useLocal
    problems = strings(1, 0);
    for k = find(needSetup)
        if kits(k).installed == ""
            problems(end+1) = kits(k).short + " is not installed (latest " + kits(k).tag + ")."; %#ok<AGROW>
        else
            problems(end+1) = kits(k).short + " " + kits(k).tag + " is out (installed: " + kits(k).installed + ")."; %#ok<AGROW>
        end
    end
    printWarn(strjoin(problems, " "));
    printWarn("Run " + setupName + " to install or update them.");
    if opts.Choose
        question = strjoin(problems, newline) + newline + newline + ...
            "Run " + setupName + " now? It installs the toolkits, then offers to " + ...
            "bring you back here to choose your skill groups.";
        installLabel = "Install updated toolkits";
        if askChoice("Toolkits need setup", question, [installLabel, "Keep existing toolkit versions"], installLabel, false) ...
                == installLabel
            printInfo("Stopping here and running " + setupName + ".");
            info.ranSetup = true;
            setupMatlabAgents(setupAgents);
            return
        end
        printInfo("Keeping the existing toolkit versions.");
    end
end

%% ---------------------------------------------------------------- 4. Choose groups
printStep(4, "Choose the skill groups");
saved = true;                          % without the window, the choices in the file stand
if opts.Choose
    printInfo("Tick the groups you want in the window, then click " + ...
        ternary(opts.ActionLabel == "", "Save selections", opts.ActionLabel) + ".");
    win = struct("title", ternary(isProject, "Choose extra skill groups for " + projectName, ...
        "Choose your MATLAB / Simulink skill groups"), ...
        "intro", ternary(isProject, "Groups from your main list are always included (ticked and locked). " + ...
        "Tick any extra groups this project needs.", ...
        "Select the MATLAB and Simulink skills you expect to use as part of your work."), ...
        "action", opts.ActionLabel);
    [choices, saved] = chooseGroups(kits, choices, old, base, win);
    if saved
        printOK("Choices saved from the window.");
    else
        printInfo("Window cancelled: the choices are unchanged.");
    end
else
    printInfo("Skipped (Choose=false): the choices in the file are kept.");
end

%% ---------------------------------------------------------------- 5. Write file
printStep(5, "Write " + skillsFile);
if isProject && ~isfile(skillsFile)
    % A new project list is written only when it adds something: no empty list
    % (and no .agents folder) in a project that needs no extra groups.
    nExtra = 0;
    for key = string(keys(choices))
        if strcmpi(choices(key), "yes") && ~isKey(base, key), nExtra = nExtra + 1; end
    end
    if ~saved || nExtra == 0
        printInfo(ternary(saved, "No extra groups ticked", "Window cancelled") + ...
            ": no project list created, the project uses the main list only.");
        fprintf("\n");
        printOK("Done. registerMatlabSkills(Scope=""project"") sets up the required groups for this project.");
        fprintf("\n");
        info.saved = saved;
        info.releases = rmfield(kits, "skills");
        return
    end
end
if ~isfolder(fileparts(skillsFile)), mkdir(fileparts(skillsFile)); end
[added, removed] = skills.diffSkills(kits, oldSkills);
if isProject                           % the change history is kept in the main list only
    history = strings(0, 1);
    entry = strings(0, 1);
else
    history = skills.readHistory(skillsFile);
    entry = skills.changeEntry(kits, old, ~isempty(history));
end
skills.writeList(skillsFile, kits, choices, added, removed, [entry; history], base, projectName);
yesGroups = strings(1, 0);             % groups set to Yes, for the summary
for k = 1:numel(kits)
    for g = [kits(k).groups.name]
        key = skills.choiceKey(kits(k).short, g);
        if isKey(base, key) || skills.getChoice(choices, kits(k).short, g) == "Yes", yesGroups(end+1) = g; end %#ok<AGROW>
    end
end
printOK("Written.");
printKV("New skills", sprintf("%d%s", numel(added), ternary(isempty(added), "", "  (" + strjoin(added, ", ") + ")")));
printKV("Removed skills", sprintf("%d%s", numel(removed), ternary(isempty(removed), "", "  (" + strjoin(removed, ", ") + ")")));
printKV("Groups set to Yes", sprintf("%d%s", numel(yesGroups), ternary(isempty(yesGroups), "", "  (" + strjoin(yesGroups, ", ") + ")")));

fprintf("\n");
if isProject
    printOK("Done. registerMatlabSkills(Scope=""project"") sets them up for this project.");
else
    printOK("Done. Run registerMatlabSkills to set up the skills of the Yes groups for all projects.");
end
fprintf("  Open the list: <a href=""matlab:edit('%s')"">%s</a>\n\n", skillsFile, skillsFile);

info.saved = saved;
info.releases = rmfield(kits, "skills");
end

function [agents, call] = agentsForSetup(~)
% What to pass to setupMatlabAgents: "Cursor" when it was set up for Cursor and Grok
% Build only last time, otherwise nothing (all agents, the default). call is how to type it.
agents = strings(1, 0);
if agentSetup.internal.savedMode() == "Cursor", agents = "Cursor"; end
call = "setupMatlabAgents(" + strjoin("""" + agents + """", ", ") + ")";
end

function [choices, saved] = chooseGroups(kits, choices, old, base, win)
% One scrolling list with a section per toolkit, one checkbox per skill group
% with its skills listed below.
% Ticked = Yes. Required groups, and in a project list the main-list groups (base),
% are shown ticked and locked. The top shows each release and what changed since
% the list was last written. win: title, intro text and action button label.
import agentSetup.internal.*
import agentSetup.internal.util.*
fig = uifigure("Name", win.title, ...
    "Tag", "chooseMatlabSkills.chooser", "Position", [100 100 860 720]);
movegui(fig, "center");
fig.CloseRequestFcn = @(f, ~) finish(f, "cancel");

main = uigridlayout(fig, [5 1], "RowHeight", {"fit", "fit", "fit", "1x", "fit"});

% Releases: one line per toolkit.
rel = strings(numel(kits), 1);
for k = 1:numel(kits)
    kt = kits(k);
    rel(k) = sprintf("%s  %s%s   (%s)", kt.short, kt.tag, skills.releasedText(kt), kt.status);
end
uilabel(main, "Text", rel, "FontWeight", "bold", "WordWrap", "on", "Tag", "releases");

uilabel(main, "WordWrap", "on", "Text", win.intro);

% Changes since the list was last written, with an info button for the details.
[summary, details] = describeChanges(kits, old);
changeRow = uigridlayout(main, [1 2], "ColumnWidth", {"1x", 28}, "Padding", [0 0 0 0]);
uilabel(changeRow, "Text", summary, "WordWrap", "on", "FontAngle", "italic", "Tag", "changes");
hasDetails = ~isempty(details);
infoBtn = uibutton(changeRow, "Text", char(9432), "FontSize", 16, "Tag", "changeDetails", ...
    "Tooltip", ternary(hasDetails, strjoin(details, newline), ""), ...
    "Visible", ternary(hasDetails, "on", "off"), ...
    "ButtonPushedFcn", @(~, ~) uialert(fig, strjoin(details, newline), ...
    "Changes since the last update", "Icon", "info"));
infoBtn.Layout.Column = 2;

% One scrolling list: a large heading and a rule per toolkit, then its groups
% (required groups first), indented under the heading.
sections = cell(1, numel(kits));
heights = {};
for k = 1:numel(kits)
    kt = kits(k);
    groups = kt.groups(arrayfun(@(g) any(kt.skills(:, 1) == g.name), kt.groups));
    [~, order] = sort(~[groups.required]);           % required groups first (sort is stable)
    sections{k} = groups(order);
    if k > 1, heights{end+1} = 18; end %#ok<AGROW>  % space before the next toolkit
    heights = [heights, {"fit", 1}, repmat({"fit"}, 1, 2 * numel(sections{k}))]; %#ok<AGROW>
end
grid = uigridlayout(main, [numel(heights), 3], "RowHeight", heights, ...
    "ColumnWidth", {22, 18, "1x"}, "RowSpacing", 3, "Scrollable", "on", "Tag", "groupList");

boxes = struct("kit", {}, "group", {}, "cb", {});
row = 0;
for k = 1:numel(kits)
    kt = kits(k);
    groups = sections{k};
    if k > 1, row = row + 1; end
    heading = uilabel(grid, "Text", kt.short + ": " + kt.name, "FontWeight", "bold", ...
        "FontSize", 20, "Tag", "heading." + kt.short);
    heading.Layout.Row = row + 1;
    heading.Layout.Column = [1 3];
    rule = uipanel(grid, "BorderType", "none", "BackgroundColor", [0.55 0.55 0.55]);
    rule.Layout.Row = row + 2;
    rule.Layout.Column = [1 3];
    row = row + 2;
    for i = 1:numel(groups)
        g = groups(i);
        members = kt.skills(kt.skills(:, 1) == g.name, 2);
        label = sprintf("%s   (%d skill%s)", g.name, numel(members), plural(numel(members)));
        fromMain = isKey(base, skills.choiceKey(kt.short, g.name));
        locked = g.required || fromMain;
        if g.required
            label = label + "   required: always included";
        elseif fromMain
            label = label + "   from your main list (all projects)";
        end
        cb = uicheckbox(grid, "Text", label, "FontWeight", "bold", ...
            "Value", locked || skills.getChoice(choices, kt.short, g.name) == "Yes", ...
            "Enable", ternary(locked, "off", "on"));
        cb.Layout.Row = row + 1;
        cb.Layout.Column = [2 3];             % indented under the toolkit heading
        skillsLabel = uilabel(grid, "Text", strjoin(members, ", "), "WordWrap", "on", ...
            "FontColor", [0.4 0.4 0.4]);
        skillsLabel.Layout.Row = row + 2;
        skillsLabel.Layout.Column = 3;        % indented under the checkbox
        row = row + 2;
        if ~locked
            cb.ValueChangedFcn = @(~, ~) refreshSave();
            boxes(end+1) = struct("kit", kt.short, "group", g.name, "cb", cb); %#ok<AGROW>
        end
    end
end

bar = uigridlayout(main, [1 5], "ColumnWidth", {"fit", "fit", "1x", "fit", "fit"}, "Padding", [0 0 0 0]);
uibutton(bar, "Text", "Tick all", "ButtonPushedFcn", @(~, ~) setAll(true));
uibutton(bar, "Text", "Clear all", "ButtonPushedFcn", @(~, ~) setAll(false));
uilabel(bar, "Text", "");
uibutton(bar, "Text", "Cancel", "ButtonPushedFcn", @(~, ~) finish(fig, "cancel"));
alwaysOn = win.action ~= "";          % e.g. "Register these skills": go ahead even unchanged
saveBtn = uibutton(bar, "Text", ternary(alwaysOn, win.action, "Save selections"), "FontWeight", "bold", ...
    "Enable", ternary(alwaysOn, "on", "off"), "Tag", "save", "ButtonPushedFcn", @(~, ~) finish(fig, "save"));
initial = boxValues();                 % Save selections is available only when this changes

    function setAll(value)
        for box = boxes, box.cb.Value = value; end
        refreshSave();
    end

    function v = boxValues()
        v = arrayfun(@(box) box.cb.Value, boxes);
    end

    function refreshSave()
        if ~alwaysOn
            saveBtn.Enable = ternary(isequal(boxValues(), initial), "off", "on");
        end
    end

fig.UserData = "cancel";
uiwait(fig);
saved = isvalid(fig) && fig.UserData == "save";
if saved
    for b = boxes
        choices(skills.choiceKey(b.kit, b.group)) = ternary(b.cb.Value, "Yes", "No");
    end
end
if isvalid(fig), delete(fig); end
end

function [summary, details] = describeChanges(kits, old)
% Summary line and detail lines: releases, groups and skills that changed
% since chosenMatlabSkills.md was last written.
import agentSetup.internal.*
import agentSetup.internal.util.*
details = strings(0, 1);
if isempty(old.items)
    summary = "No earlier list to compare with, so no changes are shown.";
    return
end
parts = strings(1, 0);
for k = 1:numel(kits)
    kt = kits(k);
    now_ = kt.short + "/" + kt.skills(:, 1).' + "/" + kt.skills(:, 2).';
    oldKit = old.items(startsWith(old.items, kt.short + "/"));
    prevTag = "";
    if isKey(old.tags, char(kt.short)), prevTag = string(old.tags(char(kt.short))); end
    tagChanged = prevTag ~= "" && prevTag ~= kt.tag;
    addedSkills = setdiff(now_, oldKit);
    goneSkills = setdiff(oldKit, now_);
    newGroups = setdiff(skills.groupsOf(now_), skills.groupsOf(oldKit));
    goneGroups = setdiff(skills.groupsOf(oldKit), skills.groupsOf(now_));

    bits = strings(1, 0);
    if tagChanged, bits(end+1) = prevTag + " -> " + kt.tag; end %#ok<AGROW>
    if ~isempty(newGroups), bits(end+1) = countText(numel(newGroups), "new group"); end %#ok<AGROW>
    if ~isempty(goneGroups), bits(end+1) = countText(numel(goneGroups), "removed group"); end %#ok<AGROW>
    if ~isempty(addedSkills), bits(end+1) = countText(numel(addedSkills), "new skill"); end %#ok<AGROW>
    if ~isempty(goneSkills), bits(end+1) = countText(numel(goneSkills), "removed skill"); end %#ok<AGROW>
    if isempty(bits), continue; end
    parts(end+1) = kt.short + ": " + strjoin(bits, ", "); %#ok<AGROW>

    details(end+1, 1) = kt.short + ternary(tagChanged, ": " + prevTag + " -> " + kt.tag, ...
        ": " + kt.tag + " (same release)"); %#ok<AGROW>
    if ~isempty(newGroups), details(end+1, 1) = "- New groups: " + strjoin(newGroups, ", "); end %#ok<AGROW>
    if ~isempty(goneGroups), details(end+1, 1) = "- Removed groups: " + strjoin(goneGroups, ", "); end %#ok<AGROW>
    details = [details; erase(skills.perGroup("New skills", addedSkills), "`")]; %#ok<AGROW>
    details = [details; erase(skills.perGroup("Removed skills", goneSkills), "`")]; %#ok<AGROW>
    details(end+1, 1) = ""; %#ok<AGROW>
end
if isempty(parts)
    summary = "No changes since this list was last updated.";
else
    summary = "Changes since this list was last updated: " + strjoin(parts, "; ") + ...
        ". Click the info button for the skills.";
    details = details(1:end-1);        % drop the trailing blank line
end
end

function s = countText(n, what)
import agentSetup.internal.util.*
s = sprintf("%d %s%s", n, what, plural(n));
end

function finish(fig, how)
fig.UserData = how;
uiresume(fig);
end
