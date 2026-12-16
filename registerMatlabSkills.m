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
%     1  Opens the skills window (CHOOSEMATLABSKILLS) so you can choose the groups.
%        Cancel stops here: nothing is changed.
%     2  Removes the skill links (and copies) that older versions of these scripts
%        made in .agents/skills, .claude/skills and .cursor/skills. Only links that
%        point into the toolkits, and copies marked .copied-by-setup, are removed.
%     3  Claude Code, Codex and GitHub Copilot: runs the MathWorks Agentic Toolkit
%        Installer's "configure" with the required groups plus your chosen groups. The
%        installer sets up every one of these agents it finds on this computer: it
%        copies the skills into ~/.claude/skills, ~/.codex/skills and
%        ~/.copilot/skills (each marked .mathworks-managed) and registers the MATLAB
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
%
%   After setupMatlabAgents("Cursor") or setupMatlabAgents("GrokBuild"), only Cursor
%   and Grok Build are set up (each one found): the installer's "configure" is not run.
%
%   When Claude Code or Codex skills are set up as well as Cursor's, a note says the
%   skills might appear twice in Cursor, which can also load .claude/skills and
%   .codex/skills.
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
%
%   See also CHOOSEMATLABSKILLS, SETUPMATLABAGENTS.

arguments
    opts.Scope (1,1) string {mustBeMember(opts.Scope, ["", "user", "project"])} = ""
    opts.ProjectFolder (1,1) string = string(pwd)
    opts.Choose (1,1) logical = usejava("desktop")
    opts.Source (1,1) string {mustBeMember(opts.Source, ["github", "local"])} = "local"
    opts.ReplaceSkillCopies (1,1) logical = true
    opts.ShowBanner (1,1) logical = true
end

% Returns nothing unless an output is asked for (r = registerMatlabSkills(...)).
result = registerSkills(opts);
if nargout > 0, varargout{1} = result; end
end

function result = registerSkills(opts)
% The work of registerMatlabSkills; see its help.

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("registerMatlabSkills:oldRelease", "registerMatlabSkills needs MATLAB R2023a or later. This is R%s.", version("-release"));
end

marker = ".mathworks-managed";                    % the installer's own marker: it takes these copies over
oldMarkers = ".matlab-customInstaller-managed";   % marker of older versions of these scripts
listName = "chosenMatlabSkills.md";
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
mainList = fullfile(home, ".agents", listName);
useInstaller = agentMode() == "all";
setupName = "setupMatlabAgents";
if opts.Scope == ""
    opts.Scope = askScope(opts.ProjectFolder, opts.Choose);
    if opts.Scope == ""
        printWarn("Cancelled: nothing was registered or removed.");
        result = struct("scope", "", "skills", strings(0, 3), "installer", "", ...
            "cursorFolder", "", "cursor", struct(), "chosen", false);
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
cursorTarget = fullfile(root, ".cursor", "skills");
grokTarget = fullfile(root, ".grok", "skills");

if opts.ShowBanner
    printBanner("Register MATLAB / Simulink skills for your coding agents");
end
printKV("Scope", opts.Scope + " (" + where + ")");
hasCursor = findCursor() ~= "";
hasGrok = findGrok() ~= "";
printKV("Agents", ternary(useInstaller, ...
    "every agent found: Claude Code, Codex, GitHub Copilot (via the MathWorks installer), Cursor and Grok Build", ...
    "Cursor and Grok Build only (as set up by setupMatlabAgents(""Cursor"") or (""GrokBuild""))"));
printKV("Cursor", ternary(hasCursor, "found", "not found: skipped (install it, then run this again)"));
printKV("Grok Build CLI", ternary(hasGrok, "found", "not found: skipped (install it, then run this again)"));

none = struct("removed", 0, "copied", 0, "skipped", 0, "replaced", 0);
result = struct("scope", opts.Scope, "skills", strings(0, 3), "installer", "", ...
    "cursorFolder", cursorTarget, "cursor", struct(), "grokFolder", grokTarget, "grok", none, "chosen", false);

% ---------------------------------------------------------------- choose
chosen = chooseMatlabSkills(Scope=opts.Scope, ProjectFolder=opts.ProjectFolder, Choose=opts.Choose, ...
    Source=opts.Source, ActionLabel="Register these skills");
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
toolkitsRoot = findToolkitsRoot();
if toolkitsRoot == ""
    printWarn("The MATLAB / Simulink Agentic Toolkits are not installed. Run setupMatlabAgents first.");
    return
end
printKV("Installed toolkits", toolkitsRoot);

% ---------------------------------------------------------------- what to set up
fprintf("\n");
core = coreRows(toolkitsRoot);
wanted = core;
for k = 1:numel(lists)              % main list; at project scope also the project's own extras
    if isfile(lists(k))
        wanted = [wanted; readYesRows(lists(k), toolkitsRoot, setupName, k > 1, false)]; %#ok<AGROW>
    end
end
wanted = uniqueSkills(wanted);
groups = unique(wanted(:, 2), "stable").';
printOK(sprintf("%d group%s (required groups included): %d skill%s.", numel(groups), plural(numel(groups)), ...
    size(wanted, 1), plural(size(wanted, 1))));

% ---------------------------------------------------------------- 1 older setups
cleanUpOldSetup(fullfile(root, [".agents", ".claude", ".cursor"], "skills"), toolkitsRoot);

% What goes into the target folders. User scope: everything wanted. Project scope:
% the required groups plus the project's own extra groups, the same set the installer's
% configure copies into a project (it always adds the required groups there, even when
% they are already set up for all projects). Cursor gets the same set on purpose, to
% match the installer: when the installer stops adding the required groups to projects,
% make Cursor skip the skills already in ~/.cursor/skills again.
instGroups = groups;
cursorWanted = wanted;
if opts.Scope == "project"
    extras = strings(0, 3);
    if isfile(lists(end)), extras = readYesRows(lists(end), toolkitsRoot, setupName, true, true); end
    instGroups = unique([unique(core(:, 2), "stable").', extras(:, 2).'], "stable");
    cursorWanted = uniqueSkills([core; extras]);
end

% ---------------------------------------------------------------- 2 installer agents
if useInstaller && isempty(instGroups)
    % With no skill group, the installer's configure still adds its required group
    % (model-based-design-core), even without Simulink. So it is not run at all.
    fprintf("\n  MathWorks Agentic Toolkit Installer: configure\n");
    printWarn("No skill groups chosen: the installer's configure was not run, because it would add");
    printWarn("the Model-Based Design Core skills anyway. Claude Code, Codex and GitHub Copilot keep");
    printWarn("their current skills and MATLAB MCP server entry (none, on a first setup). Choose at");
    printWarn("least one skill group with registerMatlabSkills to set them up.");
    result.installer = "not run: no skill groups chosen";
elseif useInstaller
    result.installer = configureWithInstaller(instGroups, opts.Scope, root);
else
    fprintf("\n");
    printInfo("Cursor and Grok Build only: the MathWorks installer's configure is not run.");
end

% ---------------------------------------------------------------- 3 Cursor
if hasCursor && contains(result.installer, "Cursor")
    fprintf("\n  Cursor\n");
    printOK("Set up by the MathWorks installer's configure above: nothing to copy here.");
    result.cursor = struct("removed", 0, "copied", 0, "skipped", 0, "replaced", 0);
elseif hasCursor
    result.cursor = syncMarkedCopies(cursorTarget, cursorWanted, toolkitsRoot, marker, oldMarkers, ...
        opts.ReplaceSkillCopies, "Cursor");
else
    fprintf("\n  Cursor\n");
    printInfo("Cursor not found: skipped, the same way the installer skips agents it does not find.");
    result.cursor = struct("removed", 0, "copied", 0, "skipped", 0, "replaced", 0);
end

% ---------------------------------------------------------------- 4 Grok Build CLI
% Not supported by the installer: the same marked copies as Cursor, in .grok/skills.
% (Grok Build also reads .claude/skills and .cursor/skills, but loads a skill name
% only once, so these copies add no duplicates.)
if hasGrok
    result.grok = syncMarkedCopies(grokTarget, cursorWanted, toolkitsRoot, marker, strings(1, 0), ...
        opts.ReplaceSkillCopies, "Grok Build");
else
    fprintf("\n  Grok Build\n");
    printInfo("Grok Build CLI not found: skipped, the same way the installer skips agents it does not find.");
end

if opts.Scope == "project" && isfolder(fullfile(root, ".git"))
    printInfo("Git repo: these skill folders are copies that registerMatlabSkills replaces on every run.");
    printInfo("Consider adding .cursor/skills/, .grok/skills/, .claude/skills/, .codex/skills/ and .github/skills/ to .gitignore.");
end
if useInstaller && hasCursor
    cursorReminder(home);
end
fprintf("\n");
printInfo("Skills load when your coding agent starts a new session.");
result.skills = cursorWanted;
end

function scope = askScope(projectFolder, canAsk)
% Ask whether to register the skills for all projects (user level) or for one
% project (project level, the given folder). "" when cancelled. Without the
% MATLAB desktop (or with Choose=false), user level.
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

function mode = agentMode()
% "all" (the default): the installer's agents, Cursor and Grok Build. "Cursor":
% Cursor and Grok Build only, after setupMatlabAgents("Cursor") or ("GrokBuild").
mode = "all";
if ispref("MatlabAgenticToolkits", "Agents")
    a = string(getpref("MatlabAgenticToolkits", "Agents"));
    if ~isempty(a) && all(a == "Cursor"), mode = "Cursor"; end
end
end

function out = configureWithInstaller(groups, scope, root)
% Run the MathWorks installer's configure with these skill groups. It sets up every
% supported agent it finds (Claude Code, Codex, GitHub Copilot) and replaces the
% skills it manages with exactly this set (it always adds the required groups).
fprintf("\n  MathWorks Agentic Toolkit Installer: configure\n");
installer = findInstaller();
if installer == ""
    printWarn("The Agentic Toolkit Installer was not found. Run setupMatlabAgents first.");
    out = "WARN: installer not found";
    return
end
args = " configure --non-interactive" + strjoin(" --skill-group " + groups, "");
if scope == "project", args = args + " --scope project --scope-path " + q(root); end
printInfo("Running: agentic-toolkit-installer" + args);
% The installer finds agents by their commands (claude, codex, copilot) on the PATH.
% A MATLAB started from the Dock, Finder or Start menu often has only a basic PATH,
% so add the folders these agents usually install their commands into.
oldPath = getenv("PATH");
added = agentCommandFolders(oldPath);
if ~isempty(added)
    setenv("PATH", strjoin([added, string(oldPath)], pathsep));
end
restorePath = onCleanup(@() setenv("PATH", oldPath));
[st, txt] = system(char(q(installer) + args));
clear restorePath
txt = stripTerminalCodes(txt);
for ln = splitlines(strtrim(txt)).'
    if strtrim(ln) ~= "", fprintf("      %s\n", strtrim(ln)); end
end
names = regexp(txt, "Configuring ([^\r\n]+?)\s*\.\.\.\s*done", "tokens");
names = string(cellfun(@(c) regexprep(c{1}, "\s*\([^)]*\)$", ""), names, "UniformOutput", false));
if isempty(names) && (st == 0 || contains(txt, "No supported agents", "IgnoreCase", true))
    % Not an error: for example a computer with only Cursor.
    printInfo("The installer found no Claude Code, Codex or GitHub Copilot command on this computer,");
    printInfo("so it set up none of them (Cursor is set up below). If one is installed, check that its");
    printInfo("command (claude, codex, copilot) runs in a terminal, then run this again.");
    out = "no supported agents found";
elseif st ~= 0
    printWarn(sprintf("The installer's configure exited with code %d. See its output above.", st));
    out = "WARN: configure failed";
else
    printOK("Set up by the installer: " + strjoin(names, ", ") + ".");
    out = strjoin(names, ", ");
end
end

function folders = agentCommandFolders(pathNow)
% Folders where Claude Code, Codex and GitHub Copilot usually put their commands
% that exist on this computer and are not on the PATH yet.
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
if ispc
    cands = [fullfile(home, ".local", "bin"), fullfile(string(getenv("APPDATA")), "npm"), ...
        fullfile(string(getenv("LOCALAPPDATA")), "Programs", "claude"), ...
        fullfile(string(getenv("LOCALAPPDATA")), "Microsoft", "WinGet", "Links")];
else
    cands = [fullfile(home, ".local", "bin"), "/opt/homebrew/bin", "/usr/local/bin", ...
        fullfile(home, ".claude", "local"), fullfile(home, ".npm-global", "bin"), ...
        fullfile(home, ".bun", "bin"), fullfile(home, ".volta", "bin")];
end
onPath = split(string(pathNow), pathsep).';
folders = strings(1, 0);
for c = cands
    if c ~= "" && isfolder(c) && ~any(strcmpi(onPath, c))
        folders(end+1) = c; %#ok<AGROW>
    end
end
end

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

function exe = findGrok()
% Where xAI's Grok Build CLI is installed ("" if not found): ~/.grok/bin, where its
% installer puts it, or a "grok" command on the PATH that is not the unrelated npm
% package of the same name (a link into node_modules).
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
exe = string(fullfile(home, ".grok", "bin", ternary(ispc, "grok.exe", "grok")));
if isfile(exe), return; end
exe = "";
[st, out] = system(ternary(ispc, "where grok 2>nul", "command -v grok 2>/dev/null"));
if st ~= 0 || strtrim(string(out)) == "", return; end
lines = splitlines(strtrim(string(out)));
cand = lines(1);
try
    real = string(java.nio.file.Paths.get(char(cand), javaArray("java.lang.String", 0)).toRealPath( ...
        javaArray("java.nio.file.LinkOption", 0)).toString());
catch
    real = cand;
end
if ~contains(real, "node_modules"), exe = cand; end
end

function p = findInstaller()
% The installer setupMatlabAgents downloaded (or was given).
p = "";
exe = ternary(ispc, "agentic-toolkit-installer.exe", "agentic-toolkit-installer");
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
cands = strings(1, 0);
if ispref("MatlabAgenticToolkits", "InstallerPath")
    cands(end+1) = string(getpref("MatlabAgenticToolkits", "InstallerPath"));
end
cands(end+1) = fullfile(home, ".matlab-agentic-setup", exe);
for c = cands
    if isfile(c), p = c; return; end
end
end

function cursorReminder(home)
% Cursor can also load Claude Code's and Codex's skill folders, which shows the
% skills twice unless that is turned off.
others = strings(1, 0);
folders = strings(1, 0);
if isfolder(fullfile(home, ".claude", "skills")), others(end+1) = "Claude Code"; folders(end+1) = "~/.claude/skills"; end
if isfolder(fullfile(home, ".codex", "skills")), others(end+1) = "Codex"; folders(end+1) = "~/.codex/skills"; end
if isempty(others), return; end
docs = "https://cursor.com/docs/skills#skill-directories";
fprintf("\n");
printNote("The skills are set up for Cursor and for " + strjoin(others, " and ") + ". Cursor can also load " + ...
    strjoin(folders, " and ") + ", so the skills might appear twice in Cursor.");
fprintf("         Turn off Cursor loading other agents' skills:\n");
fprintf("         Cursor Settings > Chat > Third-Party Imports > ""Include Third-Party Plugins, Skills, and Other Configs"".\n");
fprintf("         For more details: <a href=""matlab:web('%s','-browser')"">%s</a>\n", docs, docs);
end

%% ======================================================================
%% Cursor copies
%% ======================================================================

function c = syncMarkedCopies(target, wanted, toolkitsRoot, marker, oldMarkers, replaceCopies, label)
% The installer's refresh, for Cursor and Grok Build (label is the agent's name in
% the output): delete every copy in target that carries the
% marker (or an older marker of these scripts), then copy the wanted skills again
% from the installed toolkits and add an empty marker file, as the installer does.
% Folders without a marker are never deleted.
fprintf("\n  %s: %s\n", label, target);
c = struct("removed", 0, "copied", 0, "skipped", 0, "replaced", 0);
if ~isfolder(target), mkdir(target); end
for name = markedFolders(target, [marker, oldMarkers])
    rmdir(fullfile(target, name), "s");
    c.removed = c.removed + 1;
end
backupDir = fullfile(fileparts(target), "skills-backup", char(datetime("now", "Format", "yyyyMMdd_HHmmss")));
for k = 1:size(wanted, 1)
    name = wanted(k, 3);
    src = fullfile(toolkitsRoot, kitRepo(wanted(k, 1)), "skills-catalog", wanted(k, 2), name);
    dst = fullfile(target, name);
    if isfolder(dst) || isfile(dst)
        if ~replaceCopies
            fprintf("    ! %-44s a folder not made by this setup is in the way: left alone\n", name);
            c.skipped = c.skipped + 1;
            continue
        end
        if ~isfolder(backupDir), mkdir(backupDir); end
        movefile(dst, fullfile(backupDir, name));
        fprintf("    ~ %-44s a folder not made by this setup was moved to the backup folder\n", name);
        c.replaced = c.replaced + 1;
    end
    [ok, msg] = copyfile(src, dst);
    if ~ok
        error("registerMatlabSkills:copyFailed", "Could not copy %s to %s:\n%s", src, dst, msg);
    end
    fclose(fopen(fullfile(dst, marker), "w"));   % empty, like the installer's own marker
    c.copied = c.copied + 1;
end
printOK(sprintf("%d skill%s copied (%d earlier cop%s deleted first).", c.copied, plural(c.copied), ...
    c.removed, ternary(c.removed == 1, "y", "ies")));
if c.replaced > 0
    printInfo("Folders moved aside: " + backupDir);
end
if c.skipped > 0
    printWarn(sprintf("%d skill%s not copied because a folder of the same name is in the way (ReplaceSkillCopies=false).", ...
        c.skipped, plural(c.skipped)));
end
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

%% ======================================================================
%% Older setups
%% ======================================================================

function n = cleanUpOldSetup(folders, toolkitsRoot)
% Remove what older versions of these scripts made: links that point into a
% toolkit's skills-catalog, and copies marked .copied-by-setup. Never deletes
% through a link and never touches anything else.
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
            nHere, plural(nHere), f));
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

function removeLink(p)
% Removes only the link itself, never the files it points to.
if ispc
    [~, ~] = system(sprintf('rmdir %s', q(p)));
else
    [~, ~] = system(sprintf('rm %s', q(p)));
end
end

%% ======================================================================
%% Skills list
%% ======================================================================

function rows = coreRows(toolkitsRoot)
% The required groups, always set up as the installer does: model-based-design-core
% when Simulink is set up. matlab-core is an ordinary choice (MATK-2026.12.a made it
% optional). Rows are [kit, group, skill].
rows = strings(0, 3);
groups = strings(0, 2);
if useSimulink(), groups(end+1, :) = ["SATK", "model-based-design-core"]; end
for g = 1:size(groups, 1)
    files = dir(fullfile(toolkitsRoot, kitRepo(groups(g, 1)), "skills-catalog", groups(g, 2), "*", "SKILL.md"));
    if isempty(files)
        printWarn("Required group " + groups(g, 2) + " is not in the installed toolkit.");
        continue
    end
    printInfo(sprintf("%s group %-36s -> %d skill%s (required)", groups(g, 1), groups(g, 2), numel(files), plural(numel(files))));
    for f = 1:numel(files)
        [~, s] = fileparts(files(f).folder);
        rows(end+1, :) = [groups(g, 1), groups(g, 2), string(s)]; %#ok<AGROW>
    end
end
end

function tf = useSimulink()
% Whether setup set up Simulink (saved by setupMatlabAgents), else whether it is installed.
if ispref("MatlabAgenticToolkits", "UseSimulink")
    tf = logical(getpref("MatlabAgenticToolkits", "UseSimulink"));
else
    tf = ~isempty(ver("simulink"));
end
end

function wanted = readYesRows(file, toolkitsRoot, setupName, ownOnly, quiet)
% Every skill of each group whose Use column is Yes, as [kit, group, skill].
% The skills are taken from the installed toolkit (not from the list), so skills
% added to a group by a toolkit update are included. The "Global skills" table
% (required groups) is not part of the choices. ownOnly: only groups set to exactly
% "Yes" (a project's own extra groups, not "Yes (main list)"). quiet: no printing.
wanted = strings(0, 3);
kit = "";
for ln = splitlines(string(fileread(file))).'
    if ln == "## Change history", break; end
    if startsWith(ln, "## ")
        kit = string(regexp(ln, "\((MATK|SATK)\)", "tokens", "once"));
        if isempty(kit), kit = ""; end
        continue
    end
    if kit == "" || ~startsWith(strtrim(ln), "|"), continue; end
    cells = strtrim(split(strip(strtrim(ln), "|"), "|"));
    if numel(cells) < 3 || startsWith(cells(1), "-") || cells(1) == "Group", continue; end
    if ownOnly
        if lower(cells(end)) ~= "yes", continue; end
    elseif ~startsWith(lower(cells(end)), "y")
        continue
    end
    grp = erase(cells(1), ["*", "`"]);
    files = dir(fullfile(toolkitsRoot, kitRepo(kit), "skills-catalog", grp, "*", "SKILL.md"));
    if ~quiet
        if isempty(files)
            printWarn("Group " + grp + " is not in the installed toolkit (update it with " + setupName + ").");
        else
            printInfo(sprintf("%s group %-36s -> %d skill%s%s", kit, grp, numel(files), plural(numel(files)), ...
                ternary(ownOnly, " (this project)", "")));
        end
    end
    for f = 1:numel(files)
        [~, s] = fileparts(files(f).folder);
        wanted(end+1, :) = [kit, grp, string(s)]; %#ok<AGROW>
    end
end
end

function rows = uniqueSkills(rows)
% A skill listed twice (required group, main list, project list) is set up once.
if isempty(rows), return; end
[~, firstIdx] = unique(rows(:, 3), "stable");
rows = rows(sort(firstIdx), :);
end

function repo = kitRepo(kit)
repo = ternary(kit == "MATK", "matlab-agentic-toolkit", "simulink-agentic-toolkit");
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

%% ======================================================================
%% Small helpers
%% ======================================================================

function p = javaCanonical(p)
% Real path (symlinks in the folder path resolved), or the path itself.
try
    p = char(java.io.File(char(p)).getCanonicalPath());
catch
    p = char(p);
end
end

function p = tidyPath(p)
p = strtrim(string(p));
if ispc, p = replace(p, "/", "\"); end
p = regexprep(p, "(?<=.)[\\/]+$", "");    % no trailing separator (keeps a bare root)
end

function out = stripTerminalCodes(out)
% The installer may format its output for a terminal: drop colour and cursor codes.
out = regexprep(string(out), "\x1B\[\d*G", " ");
out = regexprep(out, "\x1B(\[[0-9;?]*[A-Za-z]|[78()][A-Za-z0-9]?)", "");
out = replace(out, char(13), "");
end

function s = q(p)
% Double-quote a path for the shell.
s = """" + string(p) + """";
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

function printKV(k, v)
fprintf("  %-22s %s\n", k + ":", v);
end

function printOK(msg),   fprintf("  [ OK ] %s\n", msg); end
function printInfo(msg), fprintf("  [ .. ] %s\n", msg); end
function printWarn(msg), fprintf(2, "  [WARN] %s\n", msg); end
function printNote(msg), fprintf("  [NOTE] %s\n", msg); end
