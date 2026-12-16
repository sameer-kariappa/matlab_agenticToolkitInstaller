function [txt, removed] = removeTomlServers(txt)
% Remove [mcp_servers.<name>] tables (and [mcp_servers.<name>.*] sub-tables) whose
% lines name an old-install path.
import agentSetup.internal.*
import agentSetup.internal.legacy.*
removed = strings(1, 0);
lines = splitlines(txt);
owner = toml.tableOwners(lines);                 % server each line belongs to
for name = unique(owner(owner ~= "")).'
    rows = owner == name;
    if any(isOldInstallPath(replace(lines(rows), "\\", "\")))
        lines(rows) = missing;
        removed(end+1) = name; %#ok<AGROW>
    end
end
txt = join(lines(~ismissing(lines)), newline);
end
