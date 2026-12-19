function found = findPreviousInstall(plat, mwSkills)
% Look for a toolkit installation from before the Agentic Toolkit Installer: the
% setupAgenticToolkit installer (agenticToolkitInstaller.mltbx) or the earlier
% agent-driven setup. These are the items MathWorks lists in "Migrate from a
% Previous Installation" (simulink-agentic-toolkit repository). The installer
% refuses to install over them with --non-interactive. Only looks; changes nothing.
% Returns an N-by-2 string array: [what, where].
import agentSetup.internal.legacy.*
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

% Add-ons from the old setup. The installer does not remove these (since v0.5.0),
% so removePreviousInstall does. (The current installer's toolboxes, such as
% "MATLAB MCP Server Toolbox", do not match.)
try
    addons = matlab.addons.installedAddons;
    old = ["MathWorks Agentic Toolkit Setup", "MATLAB MCP Core Server Toolbox"];
    for name = reshape(intersect(old, string(addons.Name)), 1, [])
        found(end+1, :) = ["MATLAB add-on", name]; %#ok<AGROW>
    end
catch
    % add-on list not available: skip this check
end

% In the agents' skills folders: links that point into an old installation (one
% outside call per folder), and unmarked copies of MathWorks skills, which the
% installer's configure refuses to replace ("not managed by MathWorks").
for skills = oldSkillFolders(home)
    if ~isfolder(skills), continue; end
    links = listLinks(skills);
    old = links(isOldInstallPath(links(:, 2)), :);
    if ~isempty(old)
        found(end+1, :) = [sprintf("%d skill link(s) to the old install", size(old, 1)), string(skills)]; %#ok<AGROW>
    end
    copies = unmarkedSkillCopies(skills, mwSkills, links(:, 1));
    if ~isempty(copies)
        found(end+1, :) = [sprintf("%d unmarked copy(s) of MathWorks skills", numel(copies)), string(skills)]; %#ok<AGROW>
    end
end

% Agent MCP configurations that still start the old MCP server.
for f = agentMcpFiles(plat)
    if isfile(f) && isOldInstallPath(replace(fileread(f), "\\", "\"))
        found(end+1, :) = ["MCP server entry for the old install", f]; %#ok<AGROW>
    end
end
end
