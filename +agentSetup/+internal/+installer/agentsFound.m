function found = agentsFound(plat)
% The agents the MathWorks installer can set up that are on this computer.
import agentSetup.internal.*
import agentSetup.internal.util.*
found = strings(1, 0);
if installer.claudeCli(plat) ~= "" || isfolder(fullfile(plat.home, ".claude")), found(end+1) = "Claude Code"; end
if findCommand("codex") ~= "" || isfolder(fullfile(plat.home, ".codex")), found(end+1) = "Codex"; end
if findCommand("copilot") ~= "" || isfolder(fullfile(plat.home, ".copilot")), found(end+1) = "GitHub Copilot"; end
if installer.openCodeCli() ~= "" || isfolder(fullfile(plat.home, ".config", "opencode")), found(end+1) = "OpenCode"; end
end
