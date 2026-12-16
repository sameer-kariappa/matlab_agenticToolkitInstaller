function txt = serverEntryText(server, serverArgs)
% An MCP server entry ("type": "stdio", "command", "args") as pretty-printed JSON.
entry = struct("type", "stdio", "command", char(server), "args", {cellstr(serverArgs)});
txt = string(jsonencode(entry, PrettyPrint=true));
end
