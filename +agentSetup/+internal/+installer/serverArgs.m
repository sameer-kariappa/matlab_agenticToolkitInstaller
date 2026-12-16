function args = serverArgs(storage)
% The "matlab" MCP server arguments recorded in the installer's state.yaml, in the
% form configure writes them: any saved args, then "--extension-file <file>" for each
% extension (paths are relative to the storage folder).
import agentSetup.internal.*
args = strings(1, 0);
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yaml.listItems(fileread(stateFile));
unq = @(v) strip(strip(strtrim(v), """"), "'");
saved = items(items(:, 1) == "mcp-servers/matlab/args", 2);
for a = saved.'
    args(end+1) = unq(a); %#ok<AGROW>
end
ext = items(items(:, 1) == "mcp-servers/matlab/extensions" & startsWith(items(:, 2), "path:"), 2);
for e = ext.'
    args(end+1:end+2) = ["--extension-file", string(fullfile(storage, unq(extractAfter(e, "path:"))))];
end
end
