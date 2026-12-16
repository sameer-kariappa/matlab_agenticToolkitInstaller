function [added, removed] = diffSkills(kits, oldSkills)
% Skills that are new since the last list, and skills that are no longer released.
added = strings(1, 0);
removed = strings(1, 0);
if isempty(oldSkills), return; end
current = strings(1, 0);
for k = 1:numel(kits)
    keys = lower(kits(k).short + "/" + kits(k).skills(:, 2).');
    current = [current, keys]; %#ok<AGROW>
    added = [added, kits(k).skills(~ismember(keys, oldSkills), 2).']; %#ok<AGROW>
end
gone = unique(oldSkills(~ismember(oldSkills, current)));
removed = extractAfter(gone, "/");
end
