function [st, out] = run(exe, args, echo)
% Run the installer: exe args. The installer finds agents by their commands
% (claude, codex, copilot) on the PATH. A MATLAB started from the Dock, Finder or
% Start menu often has only a basic PATH, and agents a company portal manages may
% not be on it at all, so the AgentFolders and the folders these agents usually
% install their commands into are added in front for this run. With echo, the
% output is shown as it comes.
arguments
    exe (1,1) string
    args (1,1) string
    echo (1,1) logical = false
end
import agentSetup.internal.*
import agentSetup.internal.util.*
oldPath = getenv("PATH");
added = installer.commandFolders(oldPath);
if ~isempty(added)
    setenv("PATH", strjoin([added, string(oldPath)], pathsep));
end
restorePath = onCleanup(@() setenv("PATH", oldPath));
cmd = char(q(exe) + " " + args);
if echo
    [st, out] = system(cmd, "-echo");
else
    [st, out] = system(cmd);
end
end
