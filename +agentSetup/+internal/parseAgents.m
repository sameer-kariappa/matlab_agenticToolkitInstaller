function [mode, explicitInstallerAgent] = parseAgents(agents)
% What to set up. No agents given (the default), "all", or any of Claude, Codex or
% Copilot: mode "all", that is every agent the MathWorks installer finds, plus
% Cursor and Grok Build. Only "Cursor" and/or "GrokBuild": mode "Cursor", that is
% Cursor and Grok Build (the agents these scripts set up themselves), each one found.
% The mode is saved as "Cursor" (the name older versions used for this mode).
import agentSetup.internal.util.*
known = ["Cursor", "GrokBuild", "Claude", "Codex", "Copilot", "all"];
out = strings(1, 0);
for a = agents
    hit = known(strcmpi(known, a));
    if isempty(hit) && any(strcmpi(a, ["Claude Code", "GitHub Copilot", "Grok Build", "Grok"]))
        hit = ternary(strcmpi(a, "Claude Code"), "Claude", ternary(strcmpi(a, "GitHub Copilot"), "Copilot", "GrokBuild"));
    end
    if isempty(hit)
        error("setupMatlabAgents:unknownAgent", ['Unknown agent "%s". Call setupMatlabAgents() to set up ' ...
            'all agents, or setupMatlabAgents("Cursor") or setupMatlabAgents("GrokBuild") for Cursor ' ...
            'and Grok Build only.'], a);
    end
    out(end+1) = hit; %#ok<AGROW>
end
mode = ternary(~isempty(out) && all(ismember(out, ["Cursor", "GrokBuild"])), "Cursor", "all");
explicitInstallerAgent = any(ismember(out, ["Claude", "Codex", "Copilot"]));
end
