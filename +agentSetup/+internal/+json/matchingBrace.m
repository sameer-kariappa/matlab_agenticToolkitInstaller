function k = matchingBrace(c, i)
% Index of the bracket that closes the one at i, skipping text inside strings.
depth = 0; inString = false; escaped = false;
for j = i:numel(c)
    ch = c(j);
    if inString
        if escaped
            escaped = false;
        elseif ch == '\'
            escaped = true;
        elseif ch == '"'
            inString = false;
        end
    elseif ch == '"'
        inString = true;
    elseif ch == '{' || ch == '['
        depth = depth + 1;
    elseif ch == '}' || ch == ']'
        depth = depth - 1;
        if depth == 0, k = j; return; end
    end
end
k = 0;
end
