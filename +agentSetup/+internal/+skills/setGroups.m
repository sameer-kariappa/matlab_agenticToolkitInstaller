function choices = setGroups(choices, kits, groups)
% The SkillGroups option: exactly these groups are Yes, the toolkits' others No. Required
% groups may be named, they are set up anyway. A name none of the toolkits has is an error.
import agentSetup.internal.*
import agentSetup.internal.util.*
groups = lower(strtrim(groups));
each = arrayfun(@(k) {[k.groups.name]}, kits);
known = unique([strings(1, 0), each{:}]);
bad = setdiff(groups, known);
if ~isempty(bad)
    error("agenticMATLAB_registerSkills:unknownGroup", "Unknown skill group: %s. The groups of your toolkits are: %s.", ...
        strjoin(bad, ", "), strjoin(known, ", "));
end
for k = kits
    for g = [k.groups.name]
        choices(skills.choiceKey(k.short, g)) = ternary(any(g == groups), "Yes", "No");
    end
end
end
