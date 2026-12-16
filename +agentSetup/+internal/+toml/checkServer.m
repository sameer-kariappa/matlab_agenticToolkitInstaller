function [ok, detail] = checkServer(file, name, server)
% Test: the TOML file has a [mcp_servers.<name>] table whose command is server.
% detail says what was found.
import agentSetup.internal.util.*
import agentSetup.internal.toml.*
ok = false;
if ~isfile(file), detail = "no " + file; return; end
[~, table] = serverTable(fileread(file), name);
cmd = regexp(strjoin(table, newline), "^\s*command\s*=\s*['""]([^'""]+)['""]", "tokens", "once", "lineanchors");
if isempty(cmd), detail = "no """ + name + """ entry in " + file; return; end
ok = samePath(string(cmd{1}), server);
detail = ternary(ok, name + " -> " + string(cmd{1}), name + " points elsewhere: " + string(cmd{1}));
end
