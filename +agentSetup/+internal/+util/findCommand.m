function exe = findCommand(name, everywhere)
% A command in the AgentFolders (see agentSetup.internal.agentFolders) first, then,
% with everywhere (the default), in the folders where agents usually install their
% commands (installer.commandFolders) and on the system PATH: the same folders in the same
% order as the installer gets. "" if none. On Windows, name.exe, name.cmd and name.bat count.
arguments
    name (1,1) string
    everywhere (1,1) logical = true
end
import agentSetup.internal.*
import agentSetup.internal.util.*
folders = agentFolders();
if everywhere, folders = [folders, installer.commandFolders(getenv("PATH"))]; end
exts = "";
if ispc, exts = [".exe", ".cmd", ".bat", ""]; end
for f = folders
    for e = exts
        c = fullfile(f, name + e);
        if isfile(c), exe = string(c); return; end
    end
end
exe = "";
if everywhere, exe = findOnPath(name); end
end
