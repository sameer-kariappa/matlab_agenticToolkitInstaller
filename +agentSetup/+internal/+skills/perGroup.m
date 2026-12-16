function L = perGroup(label, items)
% "- New skills in `group`: a, b" lines, one per group.
L = strings(0, 1);
if isempty(items), return; end
parts = split(items(:), "/");
if isvector(parts), parts = parts(:).'; end
for g = unique(parts(:, 2)).'
    L(end+1, 1) = sprintf("- %s in `%s`: %s", label, g, strjoin(parts(parts(:, 2) == g, 3).', ", ")); %#ok<AGROW>
end
end
