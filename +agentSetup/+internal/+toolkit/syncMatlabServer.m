function [result, msg, args] = syncMatlabServer(a, home, noTelemetry)
% The "matlab" MCP server entry of an agent set up here (a, an agent.Agent), for all
% projects, as the installer's configure keeps it for its agents: with the tool files of
% the chosen toolkits, and only with the MATLAB or Simulink toolkit. result: "already",
% "added", "updated", "failed", "removed", or "none" (not wanted and not there). An entry
% that starts another server is not removed.
arguments
    a (1,1) agentSetup.internal.agent.Agent
    home (1,1) string
    noTelemetry (1,1) logical = false
end
import agentSetup.internal.*
storage = string(fileparts(catalog.toolkitsRoot()));
file = a.mcpFile(home);
server = string(fullfile(storage, "bin", platform.detect().serverName));
args = installer.serverArgs(storage);
if any(ismember(["matk", "satk"], toolkit.chosen()))
    satkTools = fullfile(storage, "toolkits", "simulink-agentic-toolkit", "tools", "tools.json");
    if isempty(args) && any(toolkit.chosen() == "satk") && isfile(satkTools)
        args = ["--extension-file", string(satkTools)];      % no state.yaml: at least the Simulink tools
    end
    if (noTelemetry || installer.telemetryOff(storage)) && ~any(args == "--disable-telemetry")
        args(end+1) = "--disable-telemetry";
    end
    [result, msg] = a.setServer(file, "matlab", server, args);
    return
end
result = "none";
msg = "";
if isfile(file) && a.checkServer(file, "matlab", server)
    [ok, msg] = a.removeServer(file, "matlab");
    if ok, result = "removed"; else, result = "failed"; end
end
end
