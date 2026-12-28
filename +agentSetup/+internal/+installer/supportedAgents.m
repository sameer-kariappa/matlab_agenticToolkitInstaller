function a = supportedAgents(plat)
% The agents the MathWorks installer can set up, one struct element each, looked for the
% way the installer does (tested with v0.5.0), so that setup and the installer agree:
%   Claude Code, Codex  their command: a ~/.claude or ~/.codex folder alone does not count
%   GitHub Copilot      its command, or the user folder of VS Code (or VS Code Insiders)
%   OpenCode            its settings folder, ~/.config/opencode: the command does not count
% where is what was found ("" if none), key the word that names it in the installer's
% output, command its command, and note says why an installed agent does not count.
import agentSetup.internal.*
import agentSetup.internal.util.*
a = struct("name", {"Claude Code", "Codex", "GitHub Copilot", "OpenCode"}, ...
    "key", {"Claude", "Codex", "Copilot", "OpenCode"}, ...
    "command", {"claude", "codex", "copilot", "opencode"}, "where", "", "note", "");
a(1).where = installer.claudeCli();
a(2).where = findCommand("codex");
a(3).where = findCommand("copilot");
if a(3).where == "", a(3).where = firstFolder(fullfile(codeFolder(plat), ["Code", "Code - Insiders"], "User")); end
a(4).where = firstFolder(fullfile(plat.home, ".config", "opencode"));
if a(4).where == "" && installer.openCodeCli() ~= ""
    a(4).note = "installed, but not started yet: start OpenCode once, then run setup again";
end
end

function folder = codeFolder(plat)
% Where VS Code keeps its user folders.
if plat.isWindows
    folder = string(getenv("APPDATA"));
elseif plat.isMac
    folder = fullfile(plat.home, "Library", "Application Support");
else
    folder = fullfile(plat.home, ".config");
end
end

function f = firstFolder(folders)
f = "";
for c = string(folders)
    if isfolder(c), f = c; return; end
end
end
