function exe = findCommand(name, searchPath)
% A command in the AgentFolders (see agentSetup.internal.agentFolders) first, then,
% with searchPath (the default), on the system PATH. "" if none. On Windows,
% name.exe, name.cmd and name.bat count.
arguments
    name (1,1) string
    searchPath (1,1) logical = true
end
import agentSetup.internal.*
import agentSetup.internal.util.*
exts = "";
if ispc, exts = [".exe", ".cmd", ".bat", ""]; end
for f = agentFolders()
    for e = exts
        c = fullfile(f, name + e);
        if isfile(c), exe = string(c); return; end
    end
end
exe = "";
if searchPath, exe = findOnPath(name); end
end
