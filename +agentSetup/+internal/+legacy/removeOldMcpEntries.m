function [removed, msg] = removeOldMcpEntries(file)
% Remove, from one agent MCP configuration file, every server entry that starts the
% old MCP server (paths matched by isOldInstallPath). Other entries and the rest
% of the file are kept as they are; a backup is saved first. JSON files: entries
% under any "mcpServers" or "servers" object, also nested (for example the
% per-project entries in ~/.claude.json). TOML (Codex): [mcp_servers.<name>]
% tables, with their sub-tables. Returns the names removed, and a message when the
% file could not be changed safely.
import agentSetup.internal.*
import agentSetup.internal.legacy.*
import agentSetup.internal.util.*
removed = strings(1, 0);
msg = "";
raw = string(fileread(file));
if ~isOldInstallPath(replace(raw, "\\", "\")), return; end
if endsWith(lower(file), ".toml")
    [newText, removed] = removeTomlServers(raw);
else
    try
        jsondecode(raw);
    catch
        msg = file + " is not valid JSON, so its old MCP entries were not removed.";
        return
    end
    c = char(raw);
    top = find(c == '{', 1);
    spans = zeros(0, 2);
    [spans, removed] = oldServerSpans(c, top, spans, removed, 0);
    [~, order] = sort(spans(:, 1), "descend");
    for k = reshape(order, 1, [])
        c = json.deleteMember(c, spans(k, 1), spans(k, 2));
    end
    newText = string(c);
    try
        jsondecode(newText);
    catch
        removed = strings(1, 0);
        msg = "Could not remove the old MCP entries from " + file + " safely, so it was left as it is.";
        return
    end
end
if isempty(removed), return; end
backupFile(file);
writeText(file, newText);
end
