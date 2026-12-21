function syncServer(a, home, info, canRemove)
% The "polyspace" MCP server entry of an agent set up here (a, an agent.Agent), for all
% projects: added when Polyspace is included, otherwise removed (with canRemove). The
% entry names the Polyspace folder in info (from findInstall), so that it works when
% Polyspace is not on the PATH. An entry that starts another server is not removed.
import agentSetup.internal.*
import agentSetup.internal.util.*
file = a.mcpFile(home);
server = polyspace.serverFile();
if polyspace.included()
    storage = string(fileparts(catalog.toolkitsRoot()));
    args = installer.serverArgs(storage, "polyspace");
    if info.root ~= "", args(end+1) = "--polyspace-root=" + info.root; end
    if installer.telemetryOff(storage) && ~any(args == "--disable-telemetry"), args(end+1) = "--disable-telemetry"; end
    [result, msg] = a.setServer(file, "polyspace", server, args);
    if result == "failed"
        printWarn(msg);
        a.printManualEntry(file, "polyspace", server, args);
    else
        printOK("MCP server 'polyspace' " + ternary(result == "already", "is already", result) + " in " + ...
            a.McpFileName + "." + msg);
    end
elseif canRemove && a.checkServer(file, "polyspace", server)
    [ok, msg] = a.removeServer(file, "polyspace");
    if ok
        printOK("MCP server 'polyspace' removed from " + a.McpFileName + "." + msg);
    else
        printWarn(msg);
    end
end
end
