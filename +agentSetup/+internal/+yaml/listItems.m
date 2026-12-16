function items = listItems(txt)
% Minimal reader for the installer's state.yaml: every "- value" list item with the
% path of keys above it, as [path, value] (e.g. "a/b/c", "matlab-core").
items = strings(0, 2);
path = strings(1, 0);
depth = zeros(1, 0);
for ln = splitlines(string(txt)).'
    t = strtrim(ln);
    if t == "" || startsWith(t, "#"), continue; end
    ind = strlength(ln) - strlength(strip(ln, "left"));
    keep = depth < ind;
    path = path(keep);
    depth = depth(keep);
    if startsWith(t, "- ")
        items(end+1, :) = [strjoin(path, "/"), strtrim(extractAfter(t, 2))]; %#ok<AGROW>
    elseif contains(t, ":")
        path(end+1) = extractBefore(t, ":"); %#ok<AGROW>
        depth(end+1) = ind; %#ok<AGROW>
    end
end
end
