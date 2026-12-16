function root = toolkitsRoot()
% Where the Agentic Toolkit Installer keeps the toolkits on this computer.
import agentSetup.internal.util.*
root = "";
cands = strings(0);
for group = ["MatlabAgenticToolkits", "ClaudeAgenticToolkits"]   % new name, then the older one
    if ispref(group, "ToolkitsFolder"), cands(end+1) = string(getpref(group, "ToolkitsFolder")); end %#ok<AGROW>
end
home = homeFolder();
cands = [cands, ...
    fullfile(home, "Library", "Application Support", "MathWorks", "Agentic Toolkits", "v1", "toolkits"), ...
    fullfile(string(getenv("APPDATA")), "MathWorks", "Agentic Toolkits", "v1", "toolkits"), ...       % Windows (Roaming)
    fullfile(string(getenv("LOCALAPPDATA")), "MathWorks", "Agentic Toolkits", "v1", "toolkits"), ...  % fallback
    fullfile(home, ".MathWorks", "AgenticToolkits", "v1", "toolkits"), ...                           % Linux
    fullfile(home, ".local", "share", "MathWorks", "Agentic Toolkits", "v1", "toolkits")];             % Linux, older installers
for c = cands
    if isfolder(c), root = c; return; end
end
end
