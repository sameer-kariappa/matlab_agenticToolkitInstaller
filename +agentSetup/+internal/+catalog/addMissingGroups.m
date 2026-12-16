function groups = addMissingGroups(groups, skills)
% Groups that have skills but are not in the manifest still get listed.
for g = unique(skills(:, 1)).'
    if ~any([groups.name] == g)
        groups(end+1) = struct("name", g, "display", g, "required", false); %#ok<AGROW>
    end
end
end
