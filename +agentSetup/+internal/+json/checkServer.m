function [ok, detail] = checkServer(mcpFile, name, server)
% Test: the JSON MCP configuration file is valid and its entry "name" under
% "mcpServers" starts server. detail says what was found.
import agentSetup.internal.util.*
ok = false;
if ~isfile(mcpFile), detail = "no " + mcpFile; return; end
try
    cfg = jsondecode(fileread(mcpFile));
    e = cfg.mcpServers.(matlab.lang.makeValidName(name));
catch
    detail = "no valid """ + name + """ entry in " + mcpFile;
    return
end
ok = isfield(e, "command") && samePath(e.command, server);
detail = ternary(ok, name + " -> " + string(e.command), name + " points elsewhere: " + string(e.command));
end
