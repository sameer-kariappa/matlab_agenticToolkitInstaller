function [keys, members] = objectMembers(c, objStart)
% Members of the JSON object that starts at objStart whose values are objects:
% their names, and [key start, value {, value }] positions.
import agentSetup.internal.json.*
keys = strings(1, 0);
members = zeros(0, 3);
n = numel(c);
j = objStart + 1;
depth = 0;
while j <= n
    ch = c(j);
    if ch == '"'
        k = j + 1;
        while k <= n && c(k) ~= '"'
            if c(k) == '\', k = k + 1; end
            k = k + 1;
        end
        if depth == 0
            m = k + 1;
            while m <= n && isspace(c(m)), m = m + 1; end
            if m <= n && c(m) == ':'
                m = m + 1;
                while m <= n && isspace(c(m)), m = m + 1; end
                if m <= n && c(m) == '{'
                    e = matchingBrace(c, m);
                    keys(end+1) = string(c(j+1:k-1)); %#ok<AGROW>
                    members(end+1, :) = [j, m, e]; %#ok<AGROW>
                    j = e + 1;
                    continue
                end
            end
        end
        j = k + 1;
        continue
    elseif ch == '{' || ch == '['
        depth = depth + 1;
    elseif ch == '}' || ch == ']'
        if depth == 0, return; end
        depth = depth - 1;
    end
    j = j + 1;
end
end
