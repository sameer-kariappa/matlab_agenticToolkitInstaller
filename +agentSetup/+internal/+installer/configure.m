function out = configure(groups, scope, root)
% Run the MathWorks installer's configure with these skill groups. It sets up every
% supported agent it finds (Claude Code, Codex, GitHub Copilot, OpenCode) and replaces the
% skills it manages with exactly this set (it always adds the required groups).
% The toolkits are always named: without --toolkit, configure sets up every installed one,
% and install installs all of them. The installer does not use its saved choices here.
import agentSetup.internal.*
import agentSetup.internal.util.*
fprintf("\n  MathWorks Agentic Toolkit Installer: configure\n");
exe = installer.locate();
if exe == ""
    printWarn("The Agentic Toolkit Installer was not found. Run agenticMATLAB_setup first.");
    out = "WARN: installer not found";
    return
end
args = "configure --non-interactive" + strjoin(" --toolkit " + toolkitsToSetUp(), "") + ...
    strjoin(" --skill-group " + groups, "");
if scope == "project", args = args + " --scope project --scope-path " + q(root); end
printInfo("Running: agentic-toolkit-installer " + args);
[st, txt] = installer.run(exe, args);   % with the agents' command folders on the PATH
txt = stripTerminalCodes(txt);
for ln = splitlines(strtrim(txt)).'
    if strtrim(ln) ~= "", fprintf("      %s\n", strtrim(ln)); end
end
names = regexp(txt, "Configuring ([^\r\n]+?)\s*\.\.\.\s*done", "tokens");
names = string(cellfun(@(c) regexprep(c{1}, "\s*\([^)]*\)$", ""), names, "UniformOutput", false));
if isempty(names) && (st == 0 || contains(txt, "No supported agents", "IgnoreCase", true))
    % Not an error: for example a computer with only Cursor.
    printInfo("The installer found no Claude Code, Codex, GitHub Copilot or OpenCode command on this computer,");
    printInfo("so it set up none of them (Cursor is set up below). If one is installed, check that its");
    printInfo("command (claude, codex, copilot, opencode) runs in a terminal, then run this again. If its");
    printInfo("command is in a folder that is not on the PATH, give it with AgentFolders.");
    out = "no supported agents found";
    ok = false;
elseif st ~= 0
    printWarn(sprintf("The installer's configure exited with code %d. See its output above.", st));
    out = "WARN: configure failed";
    ok = false;
else
    printOK("Set up by the installer: " + strjoin(names, ", ") + ".");
    out = strjoin(names, ", ");
    ok = true;
end
if scope == "user"                     % see installer.recordIsCurrent
    setpref("MatlabAgenticToolkits", "ConfigureFailed", ~ok);
end
end

function kits = toolkitsToSetUp()
% The toolkits of this run (toolkit.list) that are installed: configure stops with
% an error for one that is not. With none found, all are named, so that configure reports
% what is missing instead of setting up every toolkit.
import agentSetup.internal.*
kits = [toolkit.list().repo];
installed = isfolder(fullfile(catalog.toolkitsRoot(), kits));
if any(installed), kits = kits(installed); end
end
