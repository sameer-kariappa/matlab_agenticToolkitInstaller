function v = installedVersions(toolkitsRoot)
% Installed versions from the installer's state.yaml (one folder above toolkits).
v = containers.Map();
if toolkitsRoot == "", return; end
stateFile = fullfile(fileparts(toolkitsRoot), "state.yaml");
if ~isfile(stateFile), return; end
tok = regexp(fileread(stateFile), "\n    ([a-z-]+-toolkit):\s*\n\s+version:\s*(\S+)", "tokens");
for k = 1:numel(tok)
    if ~isKey(v, tok{k}{1}), v(tok{k}{1}) = string(tok{k}{2}); end
end
end
