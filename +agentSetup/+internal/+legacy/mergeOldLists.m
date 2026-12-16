function mergeOldLists(target, oldFiles)
% Lists from older versions (claudeMatlabSkills.md, cursorMatlabSkills.md) become
% target (chosenMatlabSkills.md) the first time. The list with a change history is
% the starting point, and a group is Yes if it was Yes in any of the old lists.
% The old lists are then removed.
import agentSetup.internal.skills.*
import agentSetup.internal.util.*
found = oldFiles(arrayfun(@isfile, oldFiles));
if isfile(target) || isempty(found), return; end
hasHistory = arrayfun(@(f) ~isempty(regexp(fileread(f), "\n### ", "once")), found);
pick = find(hasHistory, 1);
if isempty(pick), pick = 1; end
start = found(pick);
yes = strings(1, 0);
for f = found
    c = readChoices(f);
    for key = string(keys(c))
        if c(key) == "Yes", yes(end+1) = key; end %#ok<AGROW>
    end
end
lines = splitlines(string(fileread(start)));
kit = "";
for i = 1:numel(lines)
    ln = lines(i);
    if ln == "## Change history", break; end
    if startsWith(ln, "## ")
        t = regexp(ln, "\((MATK|SATK)\)", "tokens", "once");
        kit = ""; if ~isempty(t), kit = string(t{1}); end
        continue
    end
    t = regexp(ln, "^\| \*\*([^*]+)\*\* \|.*\| No \|$", "tokens", "once");
    if kit ~= "" && ~isempty(t) && any(yes == choiceKey(kit, t{1}))
        lines(i) = regexprep(ln, "\| No \|$", "| Yes |");
    end
end
if ~isfolder(fileparts(target)), mkdir(fileparts(target)); end
writelines(lines, target);
for f = found, delete(f); end
printInfo("Merged your earlier skills list" + ternary(numel(found) > 1, "s", "") + " into " + target + ":");
fprintf("      %s\n", found);
end
