function [info, out] = status(exe)
% Parse "status": the Storage line and the "name @ version" toolkit lines.
import agentSetup.internal.*
import agentSetup.internal.util.*
info = struct("storage", "", "versions", containers.Map());
[st, out] = system(sprintf('%s status', q(exe)));
if st ~= 0, return; end
tok = regexp(out, "Storage:\s*([^\r\n]+)", "tokens", "once");
if ~isempty(tok), info.storage = string(strtrim(tok{1})); end
tok = regexp(out, "\n\s+([a-z-]+-(?:toolkit|server)) @ (\S+)", "tokens");
for k = 1:numel(tok)
    if ~isKey(info.versions, tok{k}{1}), info.versions(tok{k}{1}) = string(tok{k}{2}); end
end
v = installer.programVersion(exe);
if v ~= "", info.versions('agentic-toolkit-installer') = v; end
end
