function names = mathworksSkillNames(plat, storage)
% Names of the MathWorks skills: every folder holding a SKILL.md in the installed
% toolkits and in the old installation folders.
roots = string(fullfile(plat.home, [".matlab/agentic-toolkits", ".simulink-agentic-toolkit"]));
if storage ~= "", roots = [string(fullfile(storage, "toolkits")), roots]; end
names = strings(1, 0);
for r = roots
    if ~isfolder(r), continue; end
    files = dir(fullfile(r, "**", "SKILL.md"));
    for k = 1:numel(files)
        [~, nm] = fileparts(files(k).folder);
        names(end+1) = string(nm); %#ok<AGROW>
    end
end
names = unique(names);
end
