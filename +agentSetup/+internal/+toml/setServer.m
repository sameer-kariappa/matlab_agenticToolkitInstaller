function [result, msg] = setServer(file, name, server, serverArgs)
% Add or update the [mcp_servers.<name>] table in a TOML configuration file (such
% as Grok Build's ~/.grok/config.toml), starting server with serverArgs. Any
% earlier table of that name (and its sub-tables) is replaced; everything else in
% the file is kept, and a backup is saved first. Returns "already", "added",
% "updated" or "failed", and a message (the backup, or why it failed).
import agentSetup.internal.util.*
import agentSetup.internal.toml.*
msg = "";
block = ["[mcp_servers." + name + "]"; "command = " + quote(server); ...
    "args = [" + strjoin(arrayfun(@quote, serverArgs), ", ") + "]"];
old = "";
if isfile(file), old = string(fileread(file)); end
[rest, current] = serverTable(old, name);
if isequal(strip(current(strip(current) ~= "")), block)
    result = "already";
    return
end
result = ternary(isempty(current), "added", "updated");
txt = strip(rest, "right");
if txt ~= "", txt = txt + newline + newline; end
txt = txt + strjoin(block, newline) + newline;
try
    if ~isfolder(fileparts(file)), mkdir(fileparts(file)); end
    if isfile(file)
        msg = " Backup: " + backupFile(file);
    end
    writeText(file, txt);
catch err
    result = "failed";
    msg = "Could not write " + file + ": " + err.message;
end
end
