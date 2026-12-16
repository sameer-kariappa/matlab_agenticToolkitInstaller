function found = agentsFound(plat)
% The agents the MathWorks installer can set up that are on this computer.
import agentSetup.internal.*
import agentSetup.internal.util.*
found = strings(1, 0);
if installer.claudeCli(plat) ~= "" || isfolder(fullfile(plat.home, ".claude")), found(end+1) = "Claude Code"; end
if findOnPath("codex") ~= "" || isfolder(fullfile(plat.home, ".codex")), found(end+1) = "Codex"; end
if findOnPath("copilot") ~= "" || isfolder(fullfile(plat.home, ".copilot")), found(end+1) = "GitHub Copilot"; end
end
