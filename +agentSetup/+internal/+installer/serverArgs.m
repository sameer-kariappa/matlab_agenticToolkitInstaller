function args = serverArgs(storage, name)
% The arguments of the MCP server name ("matlab" by default) recorded in the installer's state.yaml, in the
% form configure writes them: any saved args, then "--extension-file <file>" for each
% extension (paths are relative to the storage folder).
arguments
    storage (1,1) string
    name (1,1) string = "matlab"
end
import agentSetup.internal.*
args = strings(1, 0);
stateFile = fullfile(storage, "state.yaml");
if storage == "" || ~isfile(stateFile), return; end
items = yaml.listItems(fileread(stateFile));
unq = @(v) strip(strip(strtrim(v), """"), "'");
saved = items(items(:, 1) == "mcp-servers/" + name + "/args", 2);
for a = saved.'
    args(end+1) = unq(a); %#ok<AGROW>
end
ext = items(items(:, 1) == "mcp-servers/" + name + "/extensions" & startsWith(items(:, 2), "path:"), 2);
for e = ext.'
    args(end+1:end+2) = ["--extension-file", string(fullfile(storage, unq(extractAfter(e, "path:"))))];
end
end
