function p = locate()
% The installer setupMatlabAgents downloaded (or was given).
import agentSetup.internal.util.*
p = "";
exe = ternary(ispc, "agentic-toolkit-installer.exe", "agentic-toolkit-installer");
home = homeFolder();
cands = strings(1, 0);
if ispref("MatlabAgenticToolkits", "InstallerPath")
    cands(end+1) = string(getpref("MatlabAgenticToolkits", "InstallerPath"));
end
cands(end+1) = fullfile(home, ".matlab-agentic-setup", exe);
for c = cands
    if isfile(c), p = c; return; end
end
end
