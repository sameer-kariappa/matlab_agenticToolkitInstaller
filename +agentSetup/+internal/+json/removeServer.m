function [ok, msg] = removeServer(mcpFile, name)
% Remove the entry "name" under "mcpServers" from a JSON MCP configuration file. The
% rest of the file is kept as it is, and a backup is saved first. Returns whether it
% was removed, and a message (the backup, or why it failed).
import agentSetup.internal.json.*
import agentSetup.internal.util.*
ok = false;
msg = "Could not remove """ + name + """ from " + mcpFile + " safely, so it was left as it is.";
c = fileread(mcpFile);
try
    jsondecode(c);
    s = keyObject(c, find(c == '{', 1), "mcpServers");
    [keys, members] = objectMembers(c, s);
    k = find(keys == name, 1);
    c = deleteMember(c, members(k, 1), members(k, 3));
    jsondecode(c);
catch
    return
end
msg = " Backup: " + backupFile(mcpFile);
writeText(mcpFile, c);
ok = true;
end
