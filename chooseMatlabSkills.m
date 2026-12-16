function info = chooseMatlabSkills(opts)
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
%        check for updates: SETUPMATLABAGENTS does that, and a warning says so.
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

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("chooseMatlabSkills:oldRelease", "chooseMatlabSkills needs MATLAB R2023a or later. This is R%s.", version("-release"));
end

agentDir = ".agents";                  % lists live in <home or project>/.agents
listName = "chosenMatlabSkills.md";
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
mainFile = fullfile(home, agentDir, listName);
here = string(fileparts(mfilename("fullpath")));
mergeOldLists(mainFile, [fullfile(home, ".claude", "claudeMatlabSkills.md"), ...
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
    mergeOldLists(skillsFile, [fullfile(project, ".claude", "claudeMatlabSkills.md"), ...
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
if findToolkitsRoot() == ""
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
[choices, oldSkills, old] = readChoices(skillsFile);
base = containers.Map();               % main-list Yes groups: locked in a project list
if isProject
    for key = string(keys(choices))    % main-list groups are re-read below, not the project's own
        if choices(key) == "Main", remove(choices, key); end
    end
    mainChoices = readChoices(mainFile);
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
toolkitsRoot = findToolkitsRoot();
printKV("Installed toolkits", ternary(toolkitsRoot == "", "(not found)", toolkitsRoot));
installed = readInstalledVersions(toolkitsRoot);
useLocal = opts.Source == "local";
for k = 1:numel(kits)
    fprintf("\n  %s (%s)\n", kits(k).name, kits(k).short);
    kit = kits(k);
    kit.installed = "";
    if isKey(installed, kit.repo), kit.installed = installed(kit.repo); end
    if useLocal && hasLocal(kit, toolkitsRoot)
        kit = readLocal(kit, toolkitsRoot);
    else
        if useLocal
            printInfo("Not installed on this computer: reading the latest release on GitHub instead.");
        end
        try
            kit = fetchFromGitHub(kit);
        catch err
            printWarn("GitHub request failed: " + err.message);
            printInfo("Falling back to the installed copy.");
            kit = readLocal(kit, toolkitsRoot);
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
    kits(k).status = releaseStatus(kits(k));
    printKV(kits(k).short, kits(k).status);
end
if useLocal
    printWarn("To update the toolkits, run " + setupName + ".");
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
        if askChoice("Toolkits need setup", question, [installLabel, "Keep existing toolkit versions"], installLabel) ...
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
        "action", opts.ActionLabel, ...
        "warning", ternary(useLocal, "To update the toolkits, run " + setupName + ".", ""));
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
[added, removed] = diffSkills(kits, oldSkills);
if isProject                           % the change history is kept in the main list only
    history = strings(0, 1);
    entry = strings(0, 1);
else
    history = readHistory(skillsFile);
    entry = changeEntry(kits, old, ~isempty(history));
end
writeList(skillsFile, kits, choices, added, removed, [entry; history], base, projectName);
yesGroups = strings(1, 0);             % groups set to Yes, for the summary
for k = 1:numel(kits)
    for g = [kits(k).groups.name]
        key = choiceKey(kits(k).short, g);
        if isKey(base, key) || getChoice(choices, kits(k).short, g) == "Yes", yesGroups(end+1) = g; end %#ok<AGROW>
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
% What to pass to setupMatlabAgents: "Cursor" when it was set up for Cursor only
% last time, otherwise nothing (all agents, the default). call is how to type it.
agents = strings(1, 0);
if ispref("MatlabAgenticToolkits", "Agents")
    saved = string(getpref("MatlabAgenticToolkits", "Agents"));
    if ~isempty(saved) && all(saved == "Cursor"), agents = "Cursor"; end
end
call = ternary(isempty(agents), "setupMatlabAgents()", "setupMatlabAgents(""Cursor"")");
end

function mergeOldLists(target, oldFiles)
% Lists from older versions (claudeMatlabSkills.md, cursorMatlabSkills.md) become
% target (chosenMatlabSkills.md) the first time. The list with a change history is
% the starting point, and a group is Yes if it was Yes in any of the old lists.
% The old lists are then removed.
found = oldFiles(arrayfun(@isfile, oldFiles));
if isfile(target) || isempty(found), return; end
hasHistory = arrayfun(@(f) ~isempty(regexp(fileread(f), "\n### ", "once")), found);
pick = find(hasHistory, 1);
if isempty(pick), pick = 1; end
start = found(pick);
yes = strings(1, 0);
for f = found
    c = readChoices(f);
    for key = string(keys(c))
        if c(key) == "Yes", yes(end+1) = key; end %#ok<AGROW>
    end
end
lines = splitlines(string(fileread(start)));
kit = "";
for i = 1:numel(lines)
    ln = lines(i);
    if ln == "## Change history", break; end
    if startsWith(ln, "## ")
        t = regexp(ln, "\((MATK|SATK)\)", "tokens", "once");
        kit = ""; if ~isempty(t), kit = string(t{1}); end
        continue
    end
    t = regexp(ln, "^\| \*\*([^*]+)\*\* \|.*\| No \|$", "tokens", "once");
    if kit ~= "" && ~isempty(t) && any(yes == choiceKey(kit, t{1}))
        lines(i) = regexprep(ln, "\| No \|$", "| Yes |");
    end
end
if ~isfolder(fileparts(target)), mkdir(fileparts(target)); end
writelines(lines, target);
for f = found, delete(f); end
printInfo("Merged your earlier skills list" + ternary(numel(found) > 1, "s", "") + " into " + target + ":");
fprintf("      %s\n", found);
end

%% ======================================================================
%% GitHub and local sources
%% ======================================================================

function kit = fetchFromGitHub(kit)
% Latest release -> its manifest.yaml -> its file tree (all SKILL.md paths).
api = "https://api.github.com/repos/matlab/" + kit.repo;
jsonOpts = weboptions("ContentType", "json", "Timeout", 30, ...
    "HeaderFields", {'User-Agent', 'MATLAB-chooseMatlabSkills'; 'Accept', 'application/vnd.github+json'});
textOpts = weboptions("ContentType", "text", "Timeout", 30, ...
    "HeaderFields", {'User-Agent', 'MATLAB-chooseMatlabSkills'});

rel = webread(api + "/releases/latest", jsonOpts);
kit.tag = string(rel.tag_name);
kit.date = string(datetime(rel.published_at, "InputFormat", "yyyy-MM-dd'T'HH:mm:ss'Z'", ...
    "TimeZone", "UTC", "Format", "yyyy-MM-dd"));
kit.url = string(rel.html_url);
printOK("Latest release " + kit.tag + " (" + kit.date + ")");

manifest = webread("https://raw.githubusercontent.com/matlab/" + kit.repo + "/" + kit.tag + "/manifest.yaml", textOpts);
kit.groups = parseManifest(manifest);

tree = webread(api + "/git/trees/" + kit.tag + "?recursive=1", jsonOpts);
items = tree.tree;
if iscell(items)
    paths = string(cellfun(@(s) s.path, items, "UniformOutput", false));
else
    paths = string({items.path});
end
tok = regexp(paths, "^skills-catalog/([^/]+)/([^/]+)/SKILL\.md$", "tokens", "once");
tok = tok(~cellfun(@isempty, tok));
kit.skills = sortrows(reshape(string([tok{:}]), 2, []).');   % [group, skill]
kit.groups = addMissingGroups(kit.groups, kit.skills);
kit.source = "GitHub";
printOK(sprintf("Read manifest.yaml and %d SKILL.md files from the release.", size(kit.skills, 1)));
end

function tf = hasLocal(kit, toolkitsRoot)
% True when the installed toolkit has what the window needs: its manifest.yaml.
tf = toolkitsRoot ~= "" && isfile(fullfile(toolkitsRoot, kit.repo, "manifest.yaml"));
end

function kit = readLocal(kit, toolkitsRoot)
% Same information from the toolkit the installer put on this computer.
root = fullfile(toolkitsRoot, kit.repo);
if toolkitsRoot == "" || ~isfolder(root)
    error("chooseMatlabSkills:noLocal", ...
        "No internet and no installed %s found. Run setupMatlabAgents first.", kit.short);
end
kit.tag = ternary(kit.installed == "", "(unknown)", kit.installed);
kit.date = "";                         % not in the installed files
kit.url = "https://github.com/matlab/" + kit.repo + "/releases";
kit.groups = parseManifest(fileread(fullfile(root, "manifest.yaml")));
files = dir(fullfile(root, "skills-catalog", "*", "*", "SKILL.md"));
skills = strings(numel(files), 2);
for f = 1:numel(files)
    [grpDir, skill] = fileparts(files(f).folder);
    [~, grp] = fileparts(grpDir);
    skills(f, :) = [string(grp), string(skill)];
end
kit.skills = sortrows(skills);
kit.groups = addMissingGroups(kit.groups, kit.skills);
kit.source = "installed copy";
printOK(sprintf("Read %d skills from %s", size(kit.skills, 1), root));
end

function groups = parseManifest(txt)
% Minimal reader for the skill-groups list in manifest.yaml:
%   - name: matlab-core / display-name: "..." / required: true
groups = struct("name", {}, "display", {}, "required", {});
lines = splitlines(string(txt));
inGroups = false;
isDuplicate = false;                   % true while reading a repeated "- name:" entry
for k = 1:numel(lines)
    ln = lines(k);
    if startsWith(ln, "skill-groups:"), inGroups = true; continue; end
    if inGroups && strlength(ln) > 0 && ~startsWith(ln, [" ", "#", "-"]), break; end   % next top-level key
    if ~inGroups, continue; end
    t = regexp(ln, "^\s*-\s*name:\s*(\S+)", "tokens", "once");
    if ~isempty(t)
        name = strip(string(t{1}), """");
        isDuplicate = ~isempty(groups) && any([groups.name] == name);
        if ~isDuplicate
            groups(end+1) = struct("name", name, "display", "", "required", false); %#ok<AGROW>
        end
        continue
    end
    if isempty(groups) || isDuplicate, continue; end
    t = regexp(ln, "^\s+display-name:\s*""?([^""]*)""?", "tokens", "once");
    if ~isempty(t), groups(end).display = string(t{1}); end
    if ~isempty(regexp(ln, "^\s+required:\s*true", "once")), groups(end).required = true; end
end
end

function groups = addMissingGroups(groups, skills)
% Groups that have skills but are not in the manifest still get listed.
for g = unique(skills(:, 1)).'
    if ~any([groups.name] == g)
        groups(end+1) = struct("name", g, "display", g, "required", false); %#ok<AGROW>
    end
end
end

function root = findToolkitsRoot()
% Where the Agentic Toolkit Installer keeps the toolkits on this computer.
root = "";
cands = strings(0);
for group = ["MatlabAgenticToolkits", "ClaudeAgenticToolkits"]   % new name, then the older one
    if ispref(group, "ToolkitsFolder"), cands(end+1) = string(getpref(group, "ToolkitsFolder")); end %#ok<AGROW>
end
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
cands = [cands, ...
    fullfile(home, "Library", "Application Support", "MathWorks", "Agentic Toolkits", "v1", "toolkits"), ...
    fullfile(string(getenv("APPDATA")), "MathWorks", "Agentic Toolkits", "v1", "toolkits"), ...       % Windows (Roaming)
    fullfile(string(getenv("LOCALAPPDATA")), "MathWorks", "Agentic Toolkits", "v1", "toolkits"), ...  % fallback
    fullfile(home, ".MathWorks", "AgenticToolkits", "v1", "toolkits"), ...                           % Linux
    fullfile(home, ".local", "share", "MathWorks", "Agentic Toolkits", "v1", "toolkits")];             % Linux, older installers
for c = cands
    if isfolder(c), root = c; return; end
end
end

function v = readInstalledVersions(toolkitsRoot)
% Installed versions from the installer's state.yaml (one folder above toolkits).
v = containers.Map();
if toolkitsRoot == "", return; end
stateFile = fullfile(fileparts(toolkitsRoot), "state.yaml");
if ~isfile(stateFile), return; end
tok = regexp(fileread(stateFile), "\n    ([a-z-]+-toolkit):\s*\n\s+version:\s*(\S+)", "tokens");
for k = 1:numel(tok)
    if ~isKey(v, tok{k}{1}), v(tok{k}{1}) = string(tok{k}{2}); end
end
end

function s = releaseStatus(kit)
if kit.installed == ""
    s = "Not installed: run setupMatlabAgents";
elseif kit.source ~= "GitHub"
    s = "Installed";
elseif kit.installed == kit.tag
    s = "Up to date";
else
    s = "Update available (" + kit.installed + " -> " + kit.tag + "): run setupMatlabAgents";
end
end

%% ======================================================================
%% chosenMatlabSkills.md read / write
%% ======================================================================

function key = choiceKey(kit, group)
key = char(lower(kit + "/" + group));
end

function [choices, oldSkills, old] = readChoices(file)
% choices:   map "matk/group" -> "Yes" / "No", from the per-toolkit tables.
% oldSkills: "matk/skill" for every skill the old list showed (used to report changes).
% old:       what the old list showed, for the change history:
%              old.items  "MATK/group/skill" for every skill (global groups included)
%              old.tags   map "MATK" -> release tag in the old release table
% Also reads the older one-row-per-skill format: only its group rows are kept.
choices = containers.Map();
oldSkills = strings(1, 0);
old = struct("items", strings(1, 0), "tags", containers.Map());
if ~isfile(file), return; end
kit = "";
isGlobal = false;
for ln = splitlines(string(fileread(file))).'
    if ln == "## Change history", break; end    % the history holds no choices
    tagTok = regexp(ln, "\((MATK|SATK)\)\s*\|\s*\[([^\]]+)\]", "tokens", "once");   % release table row
    if ~isempty(tagTok), old.tags(char(tagTok(1))) = tagTok(2); continue; end
    if startsWith(ln, "## ")
        kit = string(regexp(ln, "\((MATK|SATK)\)", "tokens", "once"));
        if isempty(kit), kit = ""; end
        isGlobal = contains(ln, "Global");
        continue
    end
    if (kit == "" && ~isGlobal) || ~startsWith(strtrim(ln), "|"), continue; end
    cells = strtrim(split(strip(strtrim(ln), "|"), "|"));
    if numel(cells) < 3 || startsWith(cells(1), "-") || any(cells(1) == ["Group", "Toolkit"]), continue; end
    rowKit = kit;
    if isGlobal, rowKit = cells(1); end
    skillCell = regexprep(erase(cells(end-1), ["*", "`"]), "\(all skills[^)]*\)", "");   % old format group row
    skills = strtrim(split(skillCell, ","));
    skills = skills(skills ~= "");
    oldSkills = [oldSkills, lower(rowKit + "/" + skills.')]; %#ok<AGROW>
    grp = erase(cells(1 + isGlobal), ["*", "`"]);
    old.items = [old.items, upper(rowKit) + "/" + grp + "/" + skills.'];
    if isGlobal
        % A group listed as global (required) stays Yes if the toolkit no longer marks
        % it required, as MATK-2026.12.a did for matlab-core.
        if ~isKey(choices, choiceKey(rowKit, grp)), choices(choiceKey(rowKit, grp)) = "Yes"; end
        continue
    end
    isOldSkillRow = numel(cells) == 3 && ~contains(cells(2), ",") && ~contains(cells(2), "all skills") ...
        && ~startsWith(cells(1), "**");
    if isOldSkillRow, continue; end   % old format: one row per skill, no group choice
    use = lower(cells(end));
    if startsWith(use, "yes (main")       % project list: comes from the main list
        choices(choiceKey(rowKit, grp)) = "Main";
    else
        choices(choiceKey(rowKit, grp)) = ternary(startsWith(use, "y"), "Yes", "No");
    end
end
end

function [added, removed] = diffSkills(kits, oldSkills)
% Skills that are new since the last list, and skills that are no longer released.
added = strings(1, 0);
removed = strings(1, 0);
if isempty(oldSkills), return; end
current = strings(1, 0);
for k = 1:numel(kits)
    keys = lower(kits(k).short + "/" + kits(k).skills(:, 2).');
    current = [current, keys]; %#ok<AGROW>
    added = [added, kits(k).skills(~ismember(keys, oldSkills), 2).']; %#ok<AGROW>
end
gone = unique(oldSkills(~ismember(oldSkills, current)));
removed = extractAfter(gone, "/");
end

function H = readHistory(file)
% Entries already in the "Change history" section of the skills list (newest first).
H = strings(0, 1);
if isfile(file)
    lines = splitlines(string(fileread(file)));
    k = find(lines == "## Change history", 1);
    if ~isempty(k)
        first = find(startsWith(lines(k+1:end), "### "), 1);
        if ~isempty(first), H = lines(k + first:end); end
    end
end
while ~isempty(H) && strtrim(H(end)) == ""
    H(end) = [];
end
end

function E = changeEntry(kits, old, hasHistory)
% New change-history entry (lines), or empty when no release, group or skill changed.
E = strings(0, 1);
if any(startsWith([kits.tag], "("))
    printInfo("A toolkit version is not known: the change history is not updated.");
    return
end
isBaseline = ~hasHistory || isempty(old.items);
stamp = string(datetime("now", "Format", "yyyy-MM-dd HH:mm"));
headline = strings(1, 0);              % short summary for the entry title
for k = 1:numel(kits)
    kt = kits(k);
    now_ = kt.short + "/" + kt.skills(:, 1).' + "/" + kt.skills(:, 2).';
    oldKit = old.items(startsWith(old.items, kt.short + "/"));
    prevTag = "";
    if isKey(old.tags, char(kt.short)), prevTag = string(old.tags(char(kt.short))); end

    if isBaseline
        E(end+1, 1) = sprintf("#### %s: %s%s", kt.short, kt.tag, releasedText(kt)); %#ok<AGROW>
        E(end+1, 1) = sprintf("- Baseline: %d skill groups, %d skills.", numel(unique(kt.skills(:, 1))), size(kt.skills, 1)); %#ok<AGROW>
        E(end+1, 1) = ""; %#ok<AGROW>
        headline(end+1) = kt.tag; %#ok<AGROW>
        continue
    end

    newGroups = setdiff(unique(kt.skills(:, 1)).', groupsOf(oldKit));
    goneGroups = setdiff(groupsOf(oldKit), unique(kt.skills(:, 1)).');
    addedSkills = setdiff(now_, oldKit);
    goneSkills = setdiff(oldKit, now_);
    tagChanged = prevTag ~= "" && prevTag ~= kt.tag;
    if ~tagChanged && isempty(addedSkills) && isempty(goneSkills)
        continue
    end

    if tagChanged
        E(end+1, 1) = sprintf("#### %s: %s -> %s%s", kt.short, prevTag, kt.tag, releasedText(kt)); %#ok<AGROW>
        headline(end+1) = kt.tag; %#ok<AGROW>
    else
        E(end+1, 1) = sprintf("#### %s: %s (skills changed within the release)", kt.short, kt.tag); %#ok<AGROW>
        headline(end+1) = kt.short + " skill changes"; %#ok<AGROW>
    end
    E(end+1, 1) = "- Installed here: " + ternary(kt.installed == "", "-", kt.installed) + " (" + kt.status + ")"; %#ok<AGROW>
    if ~isempty(newGroups), E(end+1, 1) = "- New groups: " + strjoin("`" + newGroups + "`", ", "); end %#ok<AGROW>
    if ~isempty(goneGroups), E(end+1, 1) = "- Removed groups: " + strjoin("`" + goneGroups + "`", ", "); end %#ok<AGROW>
    E = [E; perGroup("New skills", addedSkills)]; %#ok<AGROW>
    E = [E; perGroup("Removed skills", goneSkills)]; %#ok<AGROW>
    if isempty(addedSkills) && isempty(goneSkills)
        E(end+1, 1) = "- No skill or group changes."; %#ok<AGROW>
    end
    E(end+1, 1) = ""; %#ok<AGROW>
end

if isempty(E)
    printOK("No new releases and no skill changes: nothing added to the change history.");
    return
end
printOK(ternary(isBaseline, "Baseline added to the change history.", ...
    "Added to the change history: " + strjoin(headline, ", ")));
for k = 1:numel(E)
    if E(k) ~= "", fprintf("      %s\n", E(k)); end
end
E = ["### " + stamp + ": " + ternary(isBaseline, "baseline ", "") + strjoin(headline, ", "); ""; E];
end

function s = releasedText(kit)
% " (released <date>)" when the release date is known (GitHub reads only).
s = ternary(kit.date == "", "", " (released " + kit.date + ")");
end

function g = groupsOf(items)
% Unique group names from "KIT/group/skill" entries.
if isempty(items), g = strings(1, 0); return; end
parts = split(items(:), "/");
if isvector(parts), parts = parts(:).'; end
g = unique(parts(:, 2)).';
end

function L = perGroup(label, items)
% "- New skills in `group`: a, b" lines, one per group.
L = strings(0, 1);
if isempty(items), return; end
parts = split(items(:), "/");
if isvector(parts), parts = parts(:).'; end
for g = unique(parts(:, 2)).'
    L(end+1, 1) = sprintf("- %s in `%s`: %s", label, g, strjoin(parts(parts(:, 2) == g, 3).', ", ")); %#ok<AGROW>
end
end

function writeList(file, kits, choices, added, removed, history, base, projectName)
isProject = projectName ~= "";
L = strings(0, 1);
if isProject
    L(end+1) = "# MATLAB / Simulink skills for the project " + projectName;
    L(end+1) = "";
    L(end+1) = "Extra MATK / SATK skill groups for this project, on top of your main list (`~/.agents/chosenMatlabSkills.md`).";
    L(end+1) = "Groups marked `Yes (main list)` come from the main list and are always included; change them there.";
    L(end+1) = "Set **Use** to `Yes` for extra groups this project needs, then run `registerMatlabSkills(Scope=""project"")`";
    L(end+1) = "in the project folder: it sets them up for this project for every agent (`.claude/skills`, `.codex/skills`,";
    L(end+1) = "`.github/skills` through the MathWorks installer, and `.cursor/skills` for Cursor).";
else
    L(end+1) = "# MATLAB / Simulink skills for your coding agents";
    L(end+1) = "";
    L(end+1) = "These are the agent skill groups in the MATLAB Agentic Toolkit (MATK) and the Simulink Agentic Toolkit (SATK),";
    L(end+1) = "with the skills in each group. Set **Use** to `Yes` for the groups you want, then run `registerMatlabSkills`";
    L(end+1) = "to set up every skill of each Yes group for all projects and all your coding agents: Claude Code, Codex and";
    L(end+1) = "GitHub Copilot through the MathWorks installer (`~/.claude/skills`, `~/.codex/skills`, `~/.copilot/skills`),";
    L(end+1) = "and Cursor as copies in `~/.cursor/skills`.";
    L(end+1) = "";
    L(end+1) = "This is your main list. A project can add groups on top of it with its own list in `<project>/.agents/`.";
    L(end+1) = "New groups in a release are added as `No`, and new skills in a Yes group are set up the next time you run";
    L(end+1) = "`registerMatlabSkills`.";
end
L(end+1) = "";
L(end+1) = "_Last updated: " + string(datetime("now", "Format", "yyyy-MM-dd HH:mm")) + "_";
L(end+1) = "";
L(end+1) = "## Toolkit releases";
L(end+1) = "";
L(end+1) = "| Toolkit | Release | Released | Installed here | Status | Source |";
L(end+1) = "|---|---|---|---|---|---|";
for k = 1:numel(kits)
    kt = kits(k);
    L(end+1) = sprintf("| %s (%s) | [%s](%s) | %s | %s | %s | %s |", kt.name, kt.short, kt.tag, kt.url, ...
        ternary(kt.date == "", "-", kt.date), ternary(kt.installed == "", "-", kt.installed), kt.status, kt.source); %#ok<AGROW>
end
if ~isempty(added) || ~isempty(removed)
    L(end+1) = "";
    L(end+1) = "**Changes since the last update:**";
    if ~isempty(added), L(end+1) = "- New skills: " + strjoin("`" + added + "`", ", "); end
    if ~isempty(removed), L(end+1) = "- No longer in the release: " + strjoin("`" + removed + "`", ", "); end
end

% Required groups: added by the setup scripts at user level for every project.
L(end+1) = "";
L(end+1) = "## Global skills (already included for every project)";
L(end+1) = "";
L(end+1) = "The toolkits mark these groups as required, so `setupMatlabAgents` and `registerMatlabSkills` always set them up for every project and every agent. Nothing to edit here.";
L(end+1) = "";
L(end+1) = "| Toolkit | Group | Skills | Use |";
L(end+1) = "|---|---|---|---|";
for k = 1:numel(kits)
    for g = kits(k).groups
        if ~g.required, continue; end
        members = kits(k).skills(kits(k).skills(:, 1) == g.name, 2);
        L(end+1) = sprintf("| %s | **%s** | %s | Yes (global) |", kits(k).short, g.name, ...
            strjoin(members, ", ")); %#ok<AGROW>
    end
end

% Editable tables: one row per group, one per toolkit.
for k = 1:numel(kits)
    kt = kits(k);
    L(end+1) = ""; %#ok<AGROW>
    L(end+1) = sprintf("## %s (%s): %s", kt.name, kt.short, kt.tag); %#ok<AGROW>
    L(end+1) = ""; %#ok<AGROW>
    L(end+1) = "| Group | Skills | Use |"; %#ok<AGROW>
    L(end+1) = "|---|---|---|"; %#ok<AGROW>
    for g = kt.groups
        if g.required, continue; end
        members = kt.skills(kt.skills(:, 1) == g.name, 2);
        if isempty(members), continue; end
        use = getChoice(choices, kt.short, g.name);
        if isKey(base, choiceKey(kt.short, g.name)), use = "Yes (main list)"; end
        L(end+1) = sprintf("| **%s** | %s | %s |", g.name, strjoin(members, ", "), use); %#ok<AGROW>
    end
end

% Change history, newest first (main list only).
if ~isProject
    L(end+1) = "";
    L(end+1) = "## Change history";
    L(end+1) = "";
    L(end+1) = "Added by `chooseMatlabSkills` when a new MATK or SATK release appears, or skills are added or removed. Newest first.";
    L(end+1) = "";
    if isempty(history)
        L(end+1) = "_No changes recorded yet._";
    else
        L = [L(:); history(:)];
    end
end
L(end+1) = "";

fid = fopen(file, "w", "n", "UTF-8");
if fid < 0, error("chooseMatlabSkills:write", "Cannot write %s", file); end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", L);
end

%% ======================================================================
%% Checkbox window
%% ======================================================================

function [choices, saved] = chooseGroups(kits, choices, old, base, win)
% One scrolling list with a section per toolkit, one checkbox per skill group
% with its skills listed below.
% Ticked = Yes. Required groups, and in a project list the main-list groups (base),
% are shown ticked and locked. The top shows each release and what changed since
% the list was last written. win: title, intro text and action button label.
fig = uifigure("Name", win.title, ...
    "Tag", "chooseMatlabSkills.chooser", "Position", [100 100 860 720]);
movegui(fig, "center");
fig.CloseRequestFcn = @(f, ~) finish(f, "cancel");

main = uigridlayout(fig, [6 1], "RowHeight", {"fit", "fit", "fit", "fit", "1x", "fit"});

% Releases: one line per toolkit, then the update warning (local reads).
rel = strings(numel(kits), 1);
for k = 1:numel(kits)
    kt = kits(k);
    rel(k) = sprintf("%s  %s%s   (%s)", kt.short, kt.tag, releasedText(kt), kt.status);
end
uilabel(main, "Text", rel, "FontWeight", "bold", "WordWrap", "on", "Tag", "releases");
uilabel(main, "Text", "WARNING: " + win.warning, "FontWeight", "bold", "FontColor", [0.75 0.35 0], ...
    "WordWrap", "on", "Tag", "updateWarning", "Visible", ternary(win.warning == "", "off", "on"));
if win.warning == "", main.RowHeight{2} = 0; end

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
        fromMain = isKey(base, choiceKey(kt.short, g.name));
        locked = g.required || fromMain;
        if g.required
            label = label + "   required: always included";
        elseif fromMain
            label = label + "   from your main list (all projects)";
        end
        cb = uicheckbox(grid, "Text", label, "FontWeight", "bold", ...
            "Value", locked || getChoice(choices, kt.short, g.name) == "Yes", ...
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
        choices(choiceKey(b.kit, b.group)) = ternary(b.cb.Value, "Yes", "No");
    end
end
if isvalid(fig), delete(fig); end
end

function [summary, details] = describeChanges(kits, old)
% Summary line and detail lines: releases, groups and skills that changed
% since chosenMatlabSkills.md was last written.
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
    newGroups = setdiff(groupsOf(now_), groupsOf(oldKit));
    goneGroups = setdiff(groupsOf(oldKit), groupsOf(now_));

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
    details = [details; erase(perGroup("New skills", addedSkills), "`")]; %#ok<AGROW>
    details = [details; erase(perGroup("Removed skills", goneSkills), "`")]; %#ok<AGROW>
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
s = sprintf("%d %s%s", n, what, plural(n));
end

function finish(fig, how)
fig.UserData = how;
uiresume(fig);
end

function c = getChoice(choices, kit, group)
key = choiceKey(kit, group);
if isKey(choices, key), c = string(choices(key)); else, c = "No"; end
end

%% ======================================================================
%% Printing helpers
%% ======================================================================

function answer = askChoice(title, question, choices, default)
% One question with 2 buttons: a dialog in the desktop, otherwise a prompt in the
% Command Window. Closing the dialog returns "".
if usejava("desktop")
    answer = string(questdlg(char(question), char(title), char(choices(1)), char(choices(2)), char(default)));
else
    typed = strtrim(string(input(sprintf("  %s [%s, default %s]: ", replace(question, newline, " "), ...
        strjoin(choices, "/"), default), "s")));
    answer = default;
    if typed ~= ""
        hit = choices(startsWith(lower(choices), lower(typed)));
        answer = ternary(isempty(hit), "", hit(1));
    end
end
end

function out = ternary(c, a, b)
if c, out = a; else, out = b; end
end

function s = plural(n)
s = ternary(n == 1, "", "s");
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
