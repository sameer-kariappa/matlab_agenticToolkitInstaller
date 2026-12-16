function lines = serverTableText(name, server, serverArgs)
% The [mcp_servers.<name>] table that starts server with serverArgs, one line per element.
import agentSetup.internal.toml.*
lines = ["[mcp_servers." + name + "]"; "command = " + quote(server); ...
    "args = [" + strjoin(arrayfun(@quote, serverArgs), ", ") + "]"];
end
