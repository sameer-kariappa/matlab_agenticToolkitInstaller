function out = configure(groups, scope, root)
% Run the MathWorks installer's configure with these skill groups. It sets up every
% supported agent it finds (Claude Code, Codex, GitHub Copilot) and replaces the
% skills it manages with exactly this set (it always adds the required groups).
import agentSetup.internal.*
import agentSetup.internal.util.*
fprintf("\n  MathWorks Agentic Toolkit Installer: configure\n");
exe = installer.locate();
if exe == ""
    printWarn("The Agentic Toolkit Installer was not found. Run setupMatlabAgents first.");
    out = "WARN: installer not found";
    return
end
args = " configure --non-interactive" + strjoin(" --skill-group " + groups, "");
if scope == "project", args = args + " --scope project --scope-path " + q(root); end
printInfo("Running: agentic-toolkit-installer" + args);
% The installer finds agents by their commands (claude, codex, copilot) on the PATH.
% A MATLAB started from the Dock, Finder or Start menu often has only a basic PATH,
% so add the folders these agents usually install their commands into.
oldPath = getenv("PATH");
added = installer.commandFolders(oldPath);
if ~isempty(added)
    setenv("PATH", strjoin([added, string(oldPath)], pathsep));
end
restorePath = onCleanup(@() setenv("PATH", oldPath));
[st, txt] = system(char(q(exe) + args));
clear restorePath
txt = stripTerminalCodes(txt);
for ln = splitlines(strtrim(txt)).'
    if strtrim(ln) ~= "", fprintf("      %s\n", strtrim(ln)); end
end
names = regexp(txt, "Configuring ([^\r\n]+?)\s*\.\.\.\s*done", "tokens");
names = string(cellfun(@(c) regexprep(c{1}, "\s*\([^)]*\)$", ""), names, "UniformOutput", false));
if isempty(names) && (st == 0 || contains(txt, "No supported agents", "IgnoreCase", true))
    % Not an error: for example a computer with only Cursor.
    printInfo("The installer found no Claude Code, Codex or GitHub Copilot command on this computer,");
    printInfo("so it set up none of them (Cursor is set up below). If one is installed, check that its");
    printInfo("command (claude, codex, copilot) runs in a terminal, then run this again.");
    out = "no supported agents found";
elseif st ~= 0
    printWarn(sprintf("The installer's configure exited with code %d. See its output above.", st));
    out = "WARN: configure failed";
else
    printOK("Set up by the installer: " + strjoin(names, ", ") + ".");
    out = strjoin(names, ", ");
end
end
