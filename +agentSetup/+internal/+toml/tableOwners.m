function owner = tableOwners(lines)
% For each line of TOML text, the MCP server whose table it belongs to: <name> for
% lines in [mcp_servers.<name>] or its sub-tables ([mcp_servers.<name>.env], ...),
% "" for all other lines. lines is a string array (one element per line).
cells = cellstr(lines);                    % regexp returns cells even for one line
header = regexp(cells, '^\s*\[\s*mcp_servers\.("[^"]+"|[A-Za-z0-9_-]+)', "tokens", "once");
isTable = ~cellfun(@isempty, regexp(cells, '^\s*\[', "once"));
owner = strings(size(lines));
cur = "";
for k = 1:numel(lines)
    if isTable(k)
        if isempty(header{k}), cur = ""; else, cur = erase(string(header{k}{1}), """"); end
    end
    owner(k) = cur;
end
end
