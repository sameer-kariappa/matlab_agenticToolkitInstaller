function rows = results(reg, useInstaller)
% How each agent these scripts know ended up, checked now: [agent, state, detail] rows.
% reg is what agenticMATLAB_registerSkills returned; useInstaller: the MathWorks
% installer's agents are part of this setup. States:
%   "Set up", "Failed" (found, but something is missing), "Not found",
%   "Left out" (the installer's agents, with Agents="Cursor")
import agentSetup.internal.*
rows = strings(0, 3);
states = strings(0, 2);
exe = installer.locate();
if useInstaller && reg.scope == "user" && exe ~= "", states = installer.agentStatus(exe); end
for a = installer.supportedAgents(platform.detect())
    rows(end+1, :) = [a.name, installerAgent(a, reg, useInstaller, states)]; %#ok<AGROW>
end
for a = agent.list()
    rows(end+1, :) = [a.Name, ourAgent(a, reg)]; %#ok<AGROW>
end
end

function r = installerAgent(a, reg, useInstaller, states)
% [state, detail] from what configure said in this run. Its status alone is not enough:
% it also lists what an earlier run set up.
import agentSetup.internal.util.*
if ~useInstaller
    r = ["Left out", "Agents=""Cursor"" sets up Cursor, Grok Build and Devin only"];
elseif contains(reg.installer, a.key)
    k = find(contains(states(:, 1), a.key), 1);
    r = ["Set up", ""];
    if ~isempty(k), r(2) = states(k, 2); end
elseif a.where == ""
    r = ["Not found", a.note];
elseif startsWith(reg.installer, "WARN")
    r = ["Failed", "the installer's configure stopped: see its output in the skills step"];
else
    r = ["Failed", "found (" + a.where + "), but the installer did not set it up"];
end
end

function r = ourAgent(a, reg)
% [state, detail] from its files: the MCP servers it needs and the copied skills.
import agentSetup.internal.*
import agentSetup.internal.util.*
if a.locate() == ""
    r = ["Not found", ""];
    return
elseif ~reg.chosen
    r = ["Failed", "its skills were not registered"];
    return
end
good = strings(1, 0);
bad = strings(1, 0);
if reg.scope == "user"                 % MCP servers are for all projects only
    servers = strings(0, 2);
    if any(ismember(["matk", "satk"], toolkit.chosen()))
        servers(end+1, :) = ["matlab", fullfile(fileparts(catalog.toolkitsRoot()), "bin", platform.detect().serverName)];
    end
    if polyspace.included(), servers(end+1, :) = ["polyspace", polyspace.serverFile()]; end
    file = a.mcpFile(homeFolder());
    for k = 1:size(servers, 1)
        if a.checkServer(file, servers(k, 1), servers(k, 2))
            good(end+1) = servers(k, 1) + " MCP server"; %#ok<AGROW>
        else
            bad(end+1) = "no working """ + servers(k, 1) + """ MCP server in " + file; %#ok<AGROW>
        end
    end
end
nWanted = size(reg.skills, 1);
n = numel(skills.markedFolders(reg.(a.Key + "Folder"), skills.marker()));
if n == nWanted
    good(end+1) = sprintf("%d skill%s", n, plural(n));
else
    bad(end+1) = sprintf("%d of %d skills", n, nWanted);
end
if isempty(bad), r = ["Set up", strjoin(good, ", ")]; else, r = ["Failed", strjoin(bad, "; ")]; end
end
