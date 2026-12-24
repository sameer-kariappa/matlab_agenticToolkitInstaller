function choices = linkShared(choices, kits)
% A skill group name that several of the toolkits have (such as control-systems in MATK
% and SATK) is on in all of them or in none: the installer's --skill-group takes only the
% name, and turns it on in every toolkit that has it. This keeps all agents the same.
import agentSetup.internal.*
for g = skills.sharedGroups(kits)
    keys = arrayfun(@(k) string(skills.choiceKey(k.short, g)), kits(arrayfun(@(k) any([k.groups.name] == g), kits)));
    if any(arrayfun(@(k) isKey(choices, k) && choices(k) == "Yes", keys))
        for k = keys, choices(k) = "Yes"; end
    end
end
end
