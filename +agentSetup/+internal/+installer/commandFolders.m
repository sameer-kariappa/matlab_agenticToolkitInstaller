function folders = commandFolders(pathNow)
% The AgentFolders (see agentSetup.internal.agentFolders), then the folders where
% Claude Code, Codex, GitHub Copilot and OpenCode usually put their commands: those that
% exist on this computer and are not on the PATH yet.
import agentSetup.internal.util.*
home = homeFolder();
if ispc
    cands = [fullfile(home, ".local", "bin"), fullfile(string(getenv("APPDATA")), "npm"), ...
        fullfile(string(getenv("LOCALAPPDATA")), "Programs", "claude"), ...
        fullfile(string(getenv("LOCALAPPDATA")), "Microsoft", "WinGet", "Links"), ...
        fullfile(home, ".opencode", "bin")];
else
    cands = [fullfile(home, ".local", "bin"), "/opt/homebrew/bin", "/usr/local/bin", ...
        fullfile(home, ".claude", "local"), fullfile(home, ".npm-global", "bin"), ...
        fullfile(home, ".bun", "bin"), fullfile(home, ".volta", "bin"), fullfile(home, ".opencode", "bin")];
end
cands = [agentSetup.internal.agentFolders(), cands];
onPath = split(string(pathNow), pathsep).';
folders = strings(1, 0);
for c = cands
    if c ~= "" && isfolder(c) && ~any(strcmpi(onPath, c))
        folders(end+1) = c; %#ok<AGROW>
    end
end
end
