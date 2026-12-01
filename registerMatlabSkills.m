function result = registerMatlabSkills(opts)
%REGISTERMATLABSKILLS  Choose your MATLAB / Simulink skill groups and link them for your coding agents.
%
%   registerMatlabSkills()                                   % all projects
%   registerMatlabSkills(Scope="project")                    % the current folder's project
%   registerMatlabSkills(Scope="project", ProjectFolder=f)   % that project only
%   registerMatlabSkills(Choose=false)                       % no window: use the saved choices
%   r = registerMatlabSkills(...)                            % also returns what was linked
%
%   Run this after SETUPMATLABAGENTS, and again whenever you want to change
%   your skills.
%     1  Opens the skills window (CHOOSEMATLABSKILLS) so you can choose the groups.
%        Cancel stops here: nothing is linked or removed.
%     2  Links every skill of each chosen group, as installed now, into:
%          .agents/skills   always: the cross-agent folder read by Cursor, Codex,
%                           GitHub Copilot, Gemini CLI, Devin and others
%          .claude/skills   also, when Claude Code is installed (it does not read
%                           .agents); these links point at the same toolkit skills
%        Scope="user"     in your home folder (~/.agents, ~/.claude): every project,
%                         from your main list ~/.agents/chosenMatlabSkills.md
%        Scope="project"  in the project folder: your main-list groups plus the
%                         project's extra groups, <project>/.agents/chosenMatlabSkills.md
%
%   Each run changes only what is needed, in each folder:
%     - skills added to a chosen group by a toolkit update are linked,
%     - links it made earlier for groups no longer chosen are removed,
%     - links that are already right are left alone.
%   Skill folders it did not make are never changed (for example the core skills
%   set up by the setup scripts or managed by the MathWorks installer). At project
%   scope, skills already registered for all projects are not linked again.
%
%   When Cursor and Claude Code (or Codex) are both installed, a note says the
%   skills might appear twice (Cursor also loads .claude/skills and .codex/skills).
%
%   Links are symlinks on macOS/Linux and directory junctions on Windows (no admin
%   rights or Developer Mode needed). If a link cannot be made, the skill is copied
%   instead and refreshed the next time this runs.
%
%   Name-Value options:
%     Scope          "user" (default) | "project"
%     ProjectFolder  The project for Scope="project". Default: the current folder.
%     Choose         true: open the skills window first (default when the MATLAB
%                    desktop is running). false: use the choices already saved.
%     ShowBanner     Print the title banner. Default: true.
%
%   See also CHOOSEMATLABSKILLS, SETUPMATLABAGENTS.

arguments
    opts.Scope (1,1) string {mustBeMember(opts.Scope, ["user", "project"])} = "user"
    opts.ProjectFolder (1,1) string = string(pwd)
    opts.Choose (1,1) logical = usejava("desktop")
    opts.ShowBanner (1,1) logical = true
end

% These scripts need R2023a or later (Simulink Agentic Toolkit; readlines/writelines).
if exist("isMATLABReleaseOlderThan", "file") == 0 || isMATLABReleaseOlderThan("R2023a")
    error("registerMatlabSkills:oldRelease", "registerMatlabSkills needs MATLAB R2023a or later. This is R%s.", version("-release"));
end

listName = "chosenMatlabSkills.md";
home = string(ternary(ispc, getenv("USERPROFILE"), getenv("HOME")));
mainList = fullfile(home, ".agents", listName);
hasClaude = claudeInstalled(home);
dirs = ".agents";                      % skills folders to fill, under home or the project
if hasClaude, dirs(end+1) = ".claude"; end
setupName = "setupMatlabAgents";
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
folders = fullfile(root, dirs, "skills");

if opts.ShowBanner
    printBanner("Register MATLAB / Simulink skills for your coding agents");
end
printKV("Scope", opts.Scope + " (" + where + ")");
printKV("Skills folders", strjoin(folders, ", "));
printKV("Claude Code", ternary(hasClaude, "installed: .claude/skills is filled too", "not found: .agents only"));

counts = struct("already", 0, "linked", 0, "copied", 0, "removed", 0, "exists", 0, "global", 0, "missing", 0);
result = struct("scope", opts.Scope, "folders", folders, "skills", strings(0, 3), ...
    "counts", repmat(counts, 1, numel(folders)), "chosen", false);

% ---------------------------------------------------------------- choose
chosen = chooseMatlabSkills(Scope=opts.Scope, ProjectFolder=opts.ProjectFolder, Choose=opts.Choose, ...
    ActionLabel="Register these skills");
if chosen.ranSetup
    printInfo("Setup ran instead (a toolkit needed installing or updating). It offers to register");
    printInfo("the skills when it finishes; otherwise run this again.");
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

% ---------------------------------------------------------------- what to link
fprintf("\n");
wanted = strings(0, 3);
for f = lists
    if isfile(f), wanted = [wanted; readYesRows(f, toolkitsRoot, setupName)]; end %#ok<AGROW>
end
if ~isempty(wanted)
    [~, firstIdx] = unique(wanted(:, 3), "stable");   % main list and project list may overlap
    wanted = wanted(sort(firstIdx), :);
end
core = coreSkills(lists(end));
nGroups = size(unique(wanted(:, 1:2), "rows"), 1);
printOK(sprintf("%d group%s set to Yes: %d skill%s.", nGroups, plural(nGroups), ...
    size(wanted, 1), plural(size(wanted, 1))));

% ---------------------------------------------------------------- link, folder by folder
anyChange = false;
for i = 1:numel(dirs)
    target = folders(i);
    userSkills = fullfile(home, dirs(i), "skills");
    fprintf("\n  %s\n", target);
    c = linkInto(target, userSkills, opts.Scope == "project", wanted, core, toolkitsRoot, setupName);
    result.counts(i) = c;
    anyChange = anyChange || c.linked + c.copied + c.removed > 0;
end
if opts.Scope == "project" && isfolder(fullfile(root, ".git"))
    printInfo("Git repo: the links point outside the project. Consider adding " + ...
        strjoin(dirs + "/skills/", " and ") + " to .gitignore.");
end
cursorReminder(home);
if anyChange
    printInfo("Skills load when your coding agent starts a new session.");
end
result.skills = wanted;
end

%% ======================================================================
%% Linking
%% ======================================================================

function counts = linkInto(target, userSkills, isProject, wanted, core, toolkitsRoot, setupName)
% Link the wanted skills into one skills folder, remove our links for skills no
% longer wanted, and report.
counts = struct("already", 0, "linked", 0, "copied", 0, "removed", 0, "exists", 0, "global", 0, "missing", 0);
if ~isfolder(target), mkdir(target); end
known = linkMap(target);                         % one lookup for the whole folder
for k = 1:size(wanted, 1)
    name = wanted(k, 3);
    src = fullfile(toolkitsRoot, kitRepo(wanted(k, 1)), "skills-catalog", wanted(k, 2), name);
    dst = fullfile(target, name);
    if ~isfile(fullfile(src, "SKILL.md"))
        fprintf("    ? %-48s not in the installed toolkit (update it with %s)\n", name, setupName);
        counts.missing = counts.missing + 1;
        continue
    elseif isProject && isfile(fullfile(userSkills, name, "SKILL.md"))
        counts.global = counts.global + 1;       % already registered for all projects
        continue
    end
    [dstIsLink, dstTarget] = lookupLink(known, dst);
    if dstIsLink && samePath(dstTarget, src)
        counts.already = counts.already + 1;     % already right: nothing to do or print
    elseif dstIsLink && (~isfolder(dst) || isOurLink(dst, dstTarget, toolkitsRoot))
        removeLink(dst);                         % broken, or ours pointing at an old place
        how = makeLinkOrCopy(src, dst);
        fprintf("    ~ %-48s link updated%s\n", name, ternary(how == "copied", " (copied: link failed)", ""));
        counts.(how) = counts.(how) + 1;
    elseif ~dstIsLink && isfile(fullfile(dst, ".copied-by-setup"))
        rmdir(dst, "s");                         % our own copy from an earlier run: refresh it
        how = makeLinkOrCopy(src, dst);
        fprintf("    ~ %-48s earlier copy refreshed (%s)\n", name, how);
        counts.(how) = counts.(how) + 1;
    elseif isfolder(dst) || isfile(dst)
        fprintf("    = %-48s already there (not made by this script), left alone\n", name);
        counts.exists = counts.exists + 1;
    else
        how = makeLinkOrCopy(src, dst);
        fprintf("    + %-48s %s\n", name, ternary(how == "copied", "copied (link failed)", "linked"));
        counts.(how) = counts.(how) + 1;
    end
end
for d = dir(target).'
    name = string(d.name);
    if startsWith(name, ".") || any(wanted(:, 3) == name) || any(core == name), continue; end
    p = fullfile(target, name);
    [pIsLink, pTarget] = lookupLink(known, p);   % links made above are wanted: skipped
    if pIsLink && isOurLink(p, pTarget, toolkitsRoot)
        removeLink(p);
    elseif ~pIsLink && isfile(fullfile(p, ".copied-by-setup"))   % never delete through a link
        rmdir(p, "s");
    else
        continue
    end
    fprintf("    - %-48s removed (its group is no longer set to Yes)\n", name);
    counts.removed = counts.removed + 1;
end
if counts.linked + counts.copied + counts.removed == 0
    printOK(sprintf("No changes: %d skill%s already linked%s.", counts.already, plural(counts.already), ...
        ternary(counts.global > 0, sprintf(", %d already registered for all projects", counts.global), "")));
else
    printOK(sprintf("%d linked, %d copied, %d removed, %d already linked, %d already for all projects, %d left alone, %d not installed.", ...
        counts.linked, counts.copied, counts.removed, counts.already, counts.global, counts.exists, counts.missing));
end
if counts.copied > 0
    printWarn("Some skills were copied because a link could not be made. Copies do not follow");
    printWarn("toolkit updates: run this again after each update to refresh them.");
end
end

%% ======================================================================
%% Agents on this computer
%% ======================================================================

function tf = claudeInstalled(home)
% Claude Code is installed: its user folder or its command line tool exists.
cands = [fullfile(home, ".local", "bin", "claude"), fullfile(home, ".local", "bin", "claude.exe"), ...
    "/opt/homebrew/bin/claude", "/usr/local/bin/claude"];
tf = isfolder(fullfile(home, ".claude")) || any(arrayfun(@isfile, cands));
end

function tf = cursorInstalled(home)
tf = isfolder(fullfile(home, ".cursor")) || isfolder("/Applications/Cursor.app") || ...
    isfile(fullfile(string(getenv("LOCALAPPDATA")), "Programs", "cursor", "Cursor.exe"));
end

function cursorReminder(home)
% Cursor also loads Claude Code's and Codex's skill folders unless that is turned
% off, which shows skills twice when those agents are installed too.
if ~cursorInstalled(home), return; end
others = strings(1, 0);
if isfolder(fullfile(home, ".claude")), others(end+1) = "Claude Code"; end
if isfolder(fullfile(home, ".codex")), others(end+1) = "Codex"; end
if isempty(others), return; end
folders = ".agents/skills";
if any(others == "Claude Code"), folders(end+1) = ".claude/skills"; end
if any(others == "Codex"), folders(end+1) = ".codex/skills"; end
docs = "https://cursor.com/docs/skills#skill-directories";
fprintf("\n");
printNote("Cursor and " + strjoin(others, " and ") + " are both installed, so the skills might appear " + ...
    "twice in Cursor, as it looks at both " + strjoin(folders, " and ") + ".");
fprintf("         Make sure you turn off Cursor looking at third-party extensions for skills:\n");
fprintf("         Cursor Settings > Chat > Third-Party Imports > ""Include Third-Party Plugins, Skills, and Other Configs"".\n");
fprintf("         For more details: <a href=""matlab:web('%s','-browser')"">%s</a>\n", docs, docs);
end

%% ======================================================================
%% Skills list
%% ======================================================================

function wanted = readYesRows(file, toolkitsRoot, setupName)
% Every skill of each group whose Use column is Yes, as [kit, group, skill].
% The skills are taken from the installed toolkit (not from the list), so skills
% added to a group by a toolkit update are linked too. The "Global skills" table
% (core groups, set up by the setup script) is not part of the choices.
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
    if ~startsWith(lower(cells(end)), "y"), continue; end
    grp = erase(cells(1), ["*", "`"]);
    files = dir(fullfile(toolkitsRoot, kitRepo(kit), "skills-catalog", grp, "*", "SKILL.md"));
    if isempty(files)
        printWarn("Group " + grp + " is not in the installed toolkit (update it with " + setupName + ").");
    else
        printInfo(sprintf("%s group %-36s -> %d skill%s", kit, grp, numel(files), plural(numel(files))));
    end
    for f = 1:numel(files)
        [~, s] = fileparts(files(f).folder);
        wanted(end+1, :) = [kit, grp, string(s)]; %#ok<AGROW>
    end
end
if ~isempty(wanted)
    [~, firstIdx] = unique(wanted(:, 3), "stable");   % a skill listed twice is linked once
    wanted = wanted(sort(firstIdx), :);
end
end

function names = coreSkills(file)
% Skill names in the "Global skills" table (the core groups). Never removed here.
names = strings(1, 0);
inGlobal = false;
for ln = splitlines(string(fileread(file))).'
    if startsWith(ln, "## ")
        inGlobal = startsWith(ln, "## Global");
        continue
    end
    if ~inGlobal || ~startsWith(strtrim(ln), "|"), continue; end
    cells = strtrim(split(strip(strtrim(ln), "|"), "|"));
    if numel(cells) < 4 || startsWith(cells(1), "-") || cells(1) == "Toolkit", continue; end
    names = [names, strtrim(split(cells(3), ",")).']; %#ok<AGROW>
end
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
    fullfile(home, ".local", "share", "MathWorks", "Agentic Toolkits", "v1", "toolkits")];
for c = cands
    if isfolder(c), root = c; return; end
end
end

%% ======================================================================
%% Skill links (symlinks on macOS/Linux, junctions on Windows)
%% ======================================================================

function tf = isOurLink(p, target, toolkitsRoot)
% A link made by these scripts: it points into a toolkit's skills-catalog.
% target is where p points (from linkInfo).
t = tidyPath(target);
tf = contains(t, "skills-catalog") && ...
    (startsWith(t, tidyPath(toolkitsRoot), "IgnoreCase", ispc) || ~isfolder(p));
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
        tf = strcmp(javaCanonical(a), javaCanonical(b)) || (ispc && strcmpi(javaCanonical(a), javaCanonical(b)));
    catch
        % no Java: keep the text comparison
    end
end
end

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

function how = makeLinkOrCopy(src, dst)
% Link dst -> src. If the system refuses (e.g. network or synced folder,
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
    error("registerSkills:linkFailed", "Could not link or copy %s -> %s:\n%s\n%s", ...
        dst, src, strtrim(out), msg);
end
writelines("Copied by the MATLAB agentic setup scripts because a link could not be made." + newline + ...
    "Run the register or setup script again to refresh it.", fullfile(dst, ".copied-by-setup"));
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

%% ======================================================================
%% Small helpers
%% ======================================================================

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
