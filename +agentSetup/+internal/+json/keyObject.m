function [s, e] = keyObject(c, objStart, key)
% Positions of the { and } of the object value of "key", directly inside the
% object that starts at objStart (0, 0 if there is none).
import agentSetup.internal.json.*
s = 0; e = 0;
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
        name = c(j+1:k-1);
        j = k + 1;
        if depth == 0 && strcmp(name, key)
            m = j;
            while m <= n && isspace(c(m)), m = m + 1; end
            if m <= n && c(m) == ':'
                m = m + 1;
                while m <= n && isspace(c(m)), m = m + 1; end
                if m <= n && c(m) == '{'
                    s = m;
                    e = matchingBrace(c, m);
                    return
                end
            end
        end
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
