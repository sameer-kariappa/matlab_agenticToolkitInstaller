function remaining = removePreviousInstall(plat, mwSkills)
% Remove a toolkit installation from before the Agentic Toolkit Installer, the way
% the manual-install guide does it from MATLAB: setupAgenticToolkit("uninstall"),
% the old add-ons, the old install folder, the old MCP server, and the agents' MCP
% entries that start it, the agent-driven setup's folder, skill links into the old
% folders, and unmarked copies of MathWorks skills (moved to skills-backup, not
% deleted). Each part is tried on its own; a failure is reported and the rest goes
% on. Returns what findPreviousInstall still finds afterwards.
import agentSetup.internal.legacy.*
import agentSetup.internal.util.*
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

% 2. The old add-ons. Only this does it: since v0.5.0 the installer's own migration
%    no longer uninstalls MATLAB add-ons. (The current installer's toolboxes, such as
%    "MATLAB MCP Server Toolbox" and the MATLAB/Simulink Agentic Toolkits, are not
%    touched, nor is the leftover "MATLAB Agentic Toolkit: MATLAB Core Tools" from the
%    MATK rename: that one belongs to the current installer.)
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
