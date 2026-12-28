function rows = coreRows(toolkitsRoot)
% The required groups of the toolkits in this run, always set up as the installer does.
% Rows are [kit, group, skill].
import agentSetup.internal.*
import agentSetup.internal.util.*
rows = strings(0, 3);
for kit = toolkit.list()
    for group = skills.requiredGroups(kit.short)
        files = dir(fullfile(toolkitsRoot, kit.repo, "skills-catalog", group, "*", "SKILL.md"));
        if isempty(files)
            printWarn("Required group " + group + " is not in the installed toolkit.");
            continue
        end
        printInfo(sprintf("%s group %-36s -> %d skill%s (required)", kit.short, group, numel(files), plural(numel(files))));
        for f = 1:numel(files)
            [~, s] = fileparts(files(f).folder);
            rows(end+1, :) = [kit.short, group, string(s)]; %#ok<AGROW>
        end
    end
end
end
