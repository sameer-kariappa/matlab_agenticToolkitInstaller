function g = groupsOf(items)
% Unique group names from "KIT/group/skill" entries.
if isempty(items), g = strings(1, 0); return; end
parts = split(items(:), "/");
if isvector(parts), parts = parts(:).'; end
g = unique(parts(:, 2)).';
end
