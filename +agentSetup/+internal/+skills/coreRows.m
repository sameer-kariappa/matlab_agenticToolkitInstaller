function rows = coreRows(toolkitsRoot)
% The required groups, always set up as the installer does: model-based-design-core
% when Simulink is set up. matlab-core is an ordinary choice (MATK-2026.12.a made it
% optional). With Polyspace, its two required groups. Rows are [kit, group, skill].
import agentSetup.internal.*
import agentSetup.internal.util.*
rows = strings(0, 3);
groups = strings(0, 2);
if skills.useSimulink(), groups(end+1, :) = ["SATK", "model-based-design-core"]; end
if polyspace.included()
    groups = [groups; "PATK", "polyspace-core"; "PATK", "polyspace-static-core"];
end
for g = 1:size(groups, 1)
    files = dir(fullfile(toolkitsRoot, skills.kitRepo(groups(g, 1)), "skills-catalog", groups(g, 2), "*", "SKILL.md"));
    if isempty(files)
        printWarn("Required group " + groups(g, 2) + " is not in the installed toolkit.");
        continue
    end
    printInfo(sprintf("%s group %-36s -> %d skill%s (required)", groups(g, 1), groups(g, 2), numel(files), plural(numel(files))));
    for f = 1:numel(files)
        [~, s] = fileparts(files(f).folder);
        rows(end+1, :) = [groups(g, 1), groups(g, 2), string(s)]; %#ok<AGROW>
    end
end
end
