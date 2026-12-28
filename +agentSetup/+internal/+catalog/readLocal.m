function kit = readLocal(kit, toolkitsRoot)
% Same information from the toolkit the installer put on this computer.
import agentSetup.internal.*
import agentSetup.internal.util.*
root = fullfile(toolkitsRoot, kit.repo);
if toolkitsRoot == "" || ~isfolder(root)
    error("agenticMATLAB_registerSkills:noLocal", ...
        "No internet and no installed %s found. Run agenticMATLAB_setup first.", kit.short);
end
kit.tag = ternary(kit.installed == "", "(unknown)", kit.installed);
kit.date = "";                         % not in the installed files
kit.url = "https://github.com/" + kit.org + "/" + kit.repo + "/releases";
kit.groups = catalog.parseManifest(fileread(fullfile(root, "manifest.yaml")));
files = dir(fullfile(root, "skills-catalog", "*", "*", "SKILL.md"));
skills = strings(numel(files), 2);
for f = 1:numel(files)
    [grpDir, skill] = fileparts(files(f).folder);
    [~, grp] = fileparts(grpDir);
    skills(f, :) = [string(grp), string(skill)];
end
kit.skills = sortrows(skills);
kit.groups = catalog.addMissingGroups(kit.groups, kit.skills);
kit.source = "installed copy";
printOK(sprintf("Read %d skills from %s", size(kit.skills, 1), root));
end
