function [st, out] = run(exe, args, echo)
% Run the installer: exe args. The installer finds agents by their commands
% (claude, codex, copilot) on the PATH. A MATLAB started from the Dock, Finder or
% Start menu often has only a basic PATH, and agents a company portal manages may
% not be on it at all, so the AgentFolders and the folders these agents usually
% install their commands into are added in front for this run. With echo, the
% output is shown as it comes. While a log is being saved, the detailed log that the
% installer itself writes for install and configure goes next to it
% (logs/mathworks-installer-logs).
arguments
    exe (1,1) string
    args (1,1) string
    echo (1,1) logical = false
end
import agentSetup.internal.*
import agentSetup.internal.util.*
restoreTerminal = installer.plainTerminal(); %#ok<NASGU> until this function ends
oldPath = getenv("PATH");
added = installer.commandFolders(oldPath);
if ~isempty(added)
    setenv("PATH", strjoin([added, string(oldPath)], pathsep));
end
restorePath = onCleanup(@() setenv("PATH", oldPath));
if logs.activeFile() ~= "" && startsWith(args, ["install", "configure"]) && takesLogFolder(exe, extractBefore(args + " ", " "))
    args = args + " --log-folder " + q(fullfile(logs.folder(), "mathworks-installer-logs"));
end
cmd = char(q(exe) + " " + args);
if echo
    [st, out] = system(cmd, "-echo");
else
    [st, out] = system(cmd);
end
if startsWith(args, ["install", "configure"]), keepWarnings(out); end
end

function keepWarnings(out)
% The installer's own warnings ("⚠ Failed to install toolkits for R2026b"), for the list at
% the end: it can print one and still finish without an error.
import agentSetup.internal.*
import agentSetup.internal.util.*
mark = string(char(9888));
for ln = strtrim(splitlines(stripTerminalCodes(out))).'
    if startsWith(ln, mark), logs.warnings("add", "The installer says: " + strtrim(erase(ln, mark))); end
end
end

function tf = takesLogFolder(exe, command)
% Older installers may not have --log-folder and would stop with an error.
import agentSetup.internal.util.*
[st, out] = system(char(q(exe) + " " + command + " --help"));
tf = st == 0 && contains(out, "--log-folder");
end
