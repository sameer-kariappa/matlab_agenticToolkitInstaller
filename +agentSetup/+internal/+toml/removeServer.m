function [ok, msg] = removeServer(file, name)
% Remove the [mcp_servers.<name>] table and its sub-tables from a TOML configuration
% file. The rest of the file is kept, and a backup is saved first. Returns whether it
% was removed, and a message (the backup, or why it failed).
import agentSetup.internal.toml.*
import agentSetup.internal.util.*
ok = false;
rest = serverTable(fileread(file), name);
try
    msg = " Backup: " + backupFile(file);
    writeText(file, strip(rest, "right") + newline);
    ok = true;
catch err
    msg = "Could not write " + file + ": " + err.message;
end
end
