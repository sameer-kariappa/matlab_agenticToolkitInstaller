function lines = serverTableText(name, server, serverArgs)
% The [mcp_servers.<name>] table that starts server with serverArgs, one line per element.
import agentSetup.internal.toml.*
args = "";                             % arrayfun over no arguments returns a double
if ~isempty(serverArgs), args = strjoin(arrayfun(@quote, serverArgs), ", "); end
lines = ["[mcp_servers." + name + "]"; "command = " + quote(server); ...
    "args = [" + args + "]"];
end
