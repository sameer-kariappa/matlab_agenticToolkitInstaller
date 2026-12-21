function [mode, explicitInstallerAgent] = parseAgents(agents)
% What to set up. No agents given (the default), "all", or any of Claude, Codex,
% Copilot or OpenCode: mode "all", that is every agent the MathWorks installer finds, plus the
% agents these scripts set up themselves (agentSetup.internal.agent.list: Cursor,
% Grok Build). Only those agents (their Arg or Aliases, any case): mode "Cursor",
% that is those agents only, each one found. The mode is saved as "Cursor" (the
% name older versions used for this mode).
import agentSetup.internal.*
import agentSetup.internal.util.*
ours = agent.list();
installerAgents = ["Claude", "Codex", "Copilot", "OpenCode"];
spellings = ["Claude Code", "GitHub Copilot"; "Claude", "Copilot"];   % other spelling; argument
for a = ours
    spellings = [spellings, [a.Aliases; repmat(a.Arg, 1, numel(a.Aliases))]]; %#ok<AGROW>
end
known = [[ours.Arg], installerAgents, "all"];
out = strings(1, 0);
for a = agents
    hit = known(strcmpi(known, a));
    if isempty(hit), hit = spellings(2, strcmpi(spellings(1, :), a)); end
    if isempty(hit)
        error("setupMatlabAgents:unknownAgent", ['Unknown agent "%s". Call setupMatlabAgents() to set up ' ...
            'all agents, or %s for %s only.'], a, ...
            strjoin("setupMatlabAgents(""" + [ours.Arg] + """)", " or "), strjoin([ours.Name], " and "));
    end
    out(end+1) = hit(1); %#ok<AGROW>
end
mode = ternary(~isempty(out) && all(ismember(out, [ours.Arg])), "Cursor", "all");
explicitInstallerAgent = any(ismember(out, installerAgents));
end
