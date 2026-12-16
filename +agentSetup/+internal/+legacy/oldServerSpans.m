function [spans, names] = oldServerSpans(c, objStart, spans, names, level)
% Walk the JSON object at objStart (a few levels deep) and collect the members of
% "mcpServers" / "servers" objects whose entry names an old-install path.
import agentSetup.internal.*
import agentSetup.internal.legacy.*
if level > 4, return; end
[keys, members] = json.objectMembers(c, objStart);
for k = 1:numel(keys)
    if any(keys(k) == ["mcpServers", "servers"])
        [sKeys, sMembers] = json.objectMembers(c, members(k, 2));
        for j = 1:numel(sKeys)
            body = string(c(sMembers(j, 2):sMembers(j, 3)));
            if isOldInstallPath(replace(body, "\\", "\"))
                spans(end+1, :) = [sMembers(j, 1), sMembers(j, 3)]; %#ok<AGROW>
                names(end+1) = sKeys(j); %#ok<AGROW>
            end
        end
    else
        [spans, names] = oldServerSpans(c, members(k, 2), spans, names, level + 1);
    end
end
end
