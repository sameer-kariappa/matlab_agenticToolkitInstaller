function [result, msg] = setServer(mcpFile, name, server, serverArgs)
% Add or update the entry "name" under "mcpServers" in a JSON MCP configuration
% file (such as Cursor's mcp.json), starting server with serverArgs. Only that
% entry is changed: the rest of the file is kept as it is, and a backup is saved
% first. Returns "already", "added", "updated" or "failed", and a message (the
% backup, or why it failed).
import agentSetup.internal.util.*
import agentSetup.internal.json.*
msg = "";
entry = serverEntryText(server, serverArgs);
key = """" + name + """: ";
if ~isfile(mcpFile)
    folder = fileparts(mcpFile);
    if ~isfolder(folder), mkdir(folder); end
    writeText(mcpFile, "{" + newline + "  ""mcpServers"": {" + newline + "    " + key + ...
        indentText(entry, "    ") + newline + "  }" + newline + "}" + newline);
    result = "added";
    return
end
raw = string(fileread(mcpFile));
try
    cfg = jsondecode(raw);
catch
    result = "failed";
    msg = mcpFile + " is not valid JSON, so setup did not change it.";
    return
end
if isstruct(cfg) && isfield(cfg, "mcpServers") && isstruct(cfg.mcpServers) && isfield(cfg.mcpServers, matlab.lang.makeValidName(name))
    e = cfg.mcpServers.(matlab.lang.makeValidName(name));
    if isfield(e, "command") && samePath(e.command, server) && isfield(e, "args") ...
            && isequal(string(e.args(:)).', serverArgs)
        result = "already";
        return
    end
end
c = char(raw);
top = find(c == '{', 1);
if isempty(top) || ~isstruct(cfg)
    result = "failed";
    msg = mcpFile + " does not hold a JSON object, so setup did not change it.";
    return
end
[s, e] = keyObject(c, top, "mcpServers");
if s == 0                                      % no "mcpServers" yet: add it first
    body = strtrim(c(top+1:matchingBrace(c, top)-1));
    insert = newline + "  ""mcpServers"": {" + newline + "    " + key + indentText(entry, "    ") + ...
        newline + "  }" + ternary(isempty(body), newline, ",");
    newText = string(c(1:top)) + insert + string(c(top+1:end));
    result = "added";
else
    [ms, me] = keyObject(c, s, name);
    if ms > 0                                  % replace the old entry
        newText = string(c(1:ms-1)) + indentText(entry, "    ") + string(c(me+1:end));
        result = "updated";
    else                                       % add it next to the other servers
        body = strtrim(c(s+1:e-1));
        insert = newline + "    " + key + indentText(entry, "    ") + ternary(isempty(body), newline + "  ", ",");
        newText = string(c(1:s)) + insert + string(c(s+1:end));
        result = "added";
    end
end
try
    jsondecode(newText);
catch
    result = "failed";
    msg = "Could not update " + mcpFile + " safely, so it was left as it is.";
    return
end
backup = backupFile(mcpFile);
writeText(mcpFile, newText);
msg = " Backup: " + backup;
end

function s = indentText(txt, pad)
s = replace(string(txt), newline, newline + pad);
end
