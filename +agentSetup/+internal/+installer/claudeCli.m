function exe = claudeCli(plat)
% Locate the Claude Code CLI: in the AgentFolders, the usual install folders, then
% on the PATH.
import agentSetup.internal.util.*
exe = findCommand("claude", false);
if exe ~= "", return; end
if plat.isWindows
    cands = {fullfile(plat.home, ".local", "bin", "claude.exe"), ...
             fullfile(getenv("APPDATA"), "npm", "claude.cmd")};
else
    cands = {fullfile(plat.home, ".local", "bin", "claude"), "/opt/homebrew/bin/claude", ...
             "/usr/local/bin/claude", fullfile(plat.home, ".claude", "local", "claude")};
end
for k = 1:numel(cands)
    if isfile(cands{k}), exe = string(cands{k}); return; end
end
exe = findOnPath("claude");
end
