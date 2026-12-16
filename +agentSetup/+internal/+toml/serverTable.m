function [rest, table] = serverTable(txt, name)
% Split TOML text into the [mcp_servers.<name>] table with its sub-tables (table,
% one line per element), and everything else (rest, one string).
import agentSetup.internal.toml.*
lines = splitlines(string(txt));
mine = tableOwners(lines) == name;
table = lines(mine);
rest = strjoin(lines(~mine), newline);
end
