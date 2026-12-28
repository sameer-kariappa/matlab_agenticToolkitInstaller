function info = choose(opts)
% The skill group choice step of agenticMATLAB_registerSkills: reads the list, the toolkits'
% skill groups, opens the window and writes chosenMatlabSkills.md.
%
%   One list per scope, in the cross-agent .agents folder:
%     main list     ~/.agents/chosenMatlabSkills.md            (all projects)
%     project list  <project>/.agents/chosenMatlabSkills.md    (one project)
%   A project list builds on the main list: groups that are Yes in the main list are
%   shown ticked and locked, and only the extra groups are the project's own. Lists
%   from older versions (claudeMatlabSkills.md, cursorMatlabSkills.md) are merged in
%   the first time.
%
%     1  Reads the remembered choices: the ones the MathWorks installer saved, when
%        there are any (skills.installerChoices), otherwise the ones in the list.
%     2  Reads each toolkit of this run (toolkit.list): installed (Source="local"; GitHub only when
%        its local files are missing) or the latest release (Source="github").
%     3  With Source="github" only: if a toolkit is missing or out of date, offers to
%        run agenticMATLAB_setup instead (info.ranSetup).
%     4  Opens the window, one checkbox per skill group (Choose=true). Cancel leaves
%        everything as it was (info.saved is false). SkillGroups gives the groups
%        without the window.
%     5  Writes the list: release table, required groups, one table per toolkit with
%        a Use column, and in the main list a change history.
%
%   info: saved, ranSetup, list, mainList, releases.

arguments
    opts.Scope (1,1) string {mustBeMember(opts.Scope, ["user", "project"])} = "user"
    opts.ProjectFolder (1,1) string = string(pwd)
    opts.Source (1,1) string {mustBeMember(opts.Source, ["github", "local"])} = "local"
    opts.Choose (1,1) logical = usejava("desktop")
    opts.SkillGroups (1,:) string = string(missing)   % missing: not given
end
import agentSetup.internal.*
import agentSetup.internal.util.*

agentDir = ".agents";                  % lists live in <home or project>/.agents
listName = "chosenMatlabSkills.md";
home = homeFolder();
mainFile = fullfile(home, agentDir, listName);
% The repo folder (old lists of the first versions lived there): 4 levels up from
% +agentSetup/+internal/+skills/choose.m.
here = string(fileparts(fileparts(fileparts(fileparts(mfilename("fullpath"))))));
legacy.mergeOldLists(mainFile, [fullfile(home, ".claude", "claudeMatlabSkills.md"), ...
    fullfile(home, ".agents", "cursorMatlabSkills.md"), fullfile(here, "claudeMatlabSkills.md"), ...
    fullfile(here, "forCursor", "cursorMatlabSkills.md")]);
setupName = "agenticMATLAB_setup";
isProject = opts.Scope == "project";
if isProject
    if ~isfolder(opts.ProjectFolder)
        error("registerSkills:noProject", "Project folder not found: %s", opts.ProjectFolder);
    end
    project = string(javaCanonical(opts.ProjectFolder));
    skillsFile = fullfile(project, agentDir, listName);
    [~, projectName] = fileparts(project);
    legacy.mergeOldLists(skillsFile, [fullfile(project, ".claude", "claudeMatlabSkills.md"), ...
        fullfile(project, ".agents", "cursorMatlabSkills.md")]);
else
    skillsFile = mainFile;
    projectName = "";
end
info = struct("saved", false, "ranSetup", false, "list", skillsFile, "mainList", mainFile, "releases", []);

fprintf("\n%s\n  %s\n%s\n", repmat('-', 1, 78), ternary(isProject, ...
    "Choose extra skill groups for project " + projectName, ...
    "Choose your " + strjoin([toolkit.list().short], " / ") + " skill groups"), ...
    repmat('-', 1, 78));
printKV("Skills list", skillsFile + ternary(isProject, " (builds on the main list)", ""));
if isProject, printKV("Main list", mainFile); end
printKV("Source", opts.Source);

kits = toolkit.list();

%% ---------------------------------------------------------------- 1. Current choices
printStep(1, "Read the current choices");
[choices, oldSkills, old] = skills.readChoices(skillsFile);
base = containers.Map();               % main-list Yes groups: locked in a project list
projectRoot = "";
if isProject
    projectRoot = project;
    base = skills.installerChoices(skills.readChoices(mainFile), "user", "");
    for key = string(keys(base))
        if base(key) ~= "Yes", remove(base, key); end
    end
end
[choices, fromInstaller, note] = skills.installerChoices(choices, opts.Scope, projectRoot, string(keys(base)));
for line = note, printInfo(line); end
if isProject
    for key = string(keys(choices))    % main-list groups are re-read below, not the project's own
        if choices(key) == "Main", remove(choices, key); end
    end
    if ~isfile(mainFile)
        printWarn("No main list yet: run agenticMATLAB_registerSkills(Scope=""user"") to choose groups for all projects.");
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
if polyspace.included() && ~isProject && ~any(fromInstaller == "patk")   % first time: Yes for the products found here
    for g = polyspace.findInstall().groups
        key = skills.choiceKey("PATK", g);
        if ~isKey(choices, key), choices(key) = "Yes"; end
    end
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
    printWarn([strjoin(problems, " "), "Run " + setupName + " to install or update them."]);
    if opts.Choose
        question = strjoin(problems, newline) + newline + newline + ...
            "Run " + setupName + " now? It installs the toolkits, then offers to " + ...
            "bring you back here to choose your skill groups.";
        installLabel = "Install updated toolkits";
        if askChoice("Toolkits need setup", question, [installLabel, "Keep existing toolkit versions"], installLabel, false) ...
                == installLabel
            printInfo("Stopping here and running " + setupName + ".");
            info.ranSetup = true;
            agenticMATLAB_setup(toolkit.chosen(), Agents=savedMode());
            return
        end
        printInfo("Keeping the existing toolkit versions.");
    end
end

%% ---------------------------------------------------------------- 4. Choose groups
printStep(4, "Choose the skill groups");
saved = true;                          % without the window, the remembered choices stand
choices = skills.linkShared(choices, kits);
base = skills.linkShared(base, kits);
if ~any(ismissing(opts.SkillGroups))
    choices = skills.setGroups(choices, kits, opts.SkillGroups);
    printOK("Choices taken from SkillGroups.");
elseif opts.Choose
    printInfo("Tick the groups you want in the window, then click Register these skills.");
    win = struct("title", ternary(isProject, "Choose extra skill groups for " + projectName, ...
        "Choose your " + strjoin([kits.product], " / ") + " skill groups"), ...
        "intro", ternary(isProject, "Groups from your main list are always included (ticked and locked). " + ...
        "Tick any extra groups this project needs.", ...
        "Tick the groups that fit your work, then click Register these skills. Each group lists its skills. " + ...
        "You can change this later."));
    if ~isProject && any([kits.short] == "MATK") && ~any(string(values(choices)) == "Yes")
        win.intro = win.intro + newline + "Not sure? matlab-core is a good start.";
    end
    if ~isempty(note), win.intro = strjoin([win.intro, note], newline); end
    [choices, saved] = skills.chooseGroups(kits, choices, old, base, win);
    if saved
        printOK("Choices taken from the window.");
    else
        printInfo("Window cancelled: the choices are unchanged.");
    end
else
    printInfo("Skipped (Choose=false): the remembered choices are used.");
end

%% ---------------------------------------------------------------- 5. Write file
printStep(5, "Write " + skillsFile);
info.saved = saved;
info.releases = rmfield(kits, "skills");
if ~saved
    printInfo("Window cancelled: the list is not changed.");
    return
end
if isProject && ~isfile(skillsFile)
    % A new project list is written only when it adds something: no empty list
    % (and no .agents folder) in a project that needs no extra groups.
    nExtra = 0;
    for key = string(keys(choices))
        if strcmpi(choices(key), "yes") && ~isKey(base, key), nExtra = nExtra + 1; end
    end
    if nExtra == 0
        printInfo("No extra groups ticked: no project list created, the project uses the main list only.");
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
if ~isProject, legacy.forgetToolkitPrefs(); end   % the list has the toolkits now
printOK("Written.");
printKV("New skills", sprintf("%d%s", numel(added), ternary(isempty(added), "", "  (" + strjoin(added, ", ") + ")")));
printKV("Removed skills", sprintf("%d%s", numel(removed), ternary(isempty(removed), "", "  (" + strjoin(removed, ", ") + ")")));
printKV("Groups set to Yes", sprintf("%d%s", numel(yesGroups), ternary(isempty(yesGroups), "", "  (" + strjoin(yesGroups, ", ") + ")")));
fprintf("  Open the list: <a href=""matlab:edit('%s')"">%s</a>\n", skillsFile, skillsFile);
end
