function wanted = readYesRows(file, toolkitsRoot, setupName, ownOnly, quiet)
% Every skill of each group whose Use column is Yes, as [kit, group, skill].
% The skills are taken from the installed toolkit (not from the list), so skills
% added to a group by a toolkit update are included. The "Global skills" table
% (required groups) is not part of the choices. ownOnly: only groups set to exactly
% "Yes" (a project's own extra groups, not "Yes (main list)"). quiet: no printing.
import agentSetup.internal.*
import agentSetup.internal.util.*
wanted = strings(0, 3);
kit = "";
shorts = strjoin([catalog.allToolkits().short], "|");   % Polyspace groups count only when it is included
for ln = splitlines(string(fileread(file))).'
    if ln == "## Change history", break; end
    if startsWith(ln, "## ")
        kit = string(regexp(ln, "\((" + shorts + ")\)", "tokens", "once"));
        if isempty(kit), kit = ""; end
        continue
    end
    if kit == "" || ~startsWith(strtrim(ln), "|"), continue; end
    cells = strtrim(split(strip(strtrim(ln), "|"), "|"));
    if numel(cells) < 3 || startsWith(cells(1), "-") || cells(1) == "Group", continue; end
    if ownOnly
        if lower(cells(end)) ~= "yes", continue; end
    elseif ~startsWith(lower(cells(end)), "y")
        continue
    end
    grp = erase(cells(1), ["*", "`"]);
    files = dir(fullfile(toolkitsRoot, skills.kitRepo(kit), "skills-catalog", grp, "*", "SKILL.md"));
    if ~quiet
        if isempty(files)
            printWarn("Group " + grp + " is not in the installed toolkit (update it with " + setupName + ").");
        else
            printInfo(sprintf("%s group %-36s -> %d skill%s%s", kit, grp, numel(files), plural(numel(files)), ...
                ternary(ownOnly, " (this project)", "")));
        end
    end
    for f = 1:numel(files)
        [~, s] = fileparts(files(f).folder);
        wanted(end+1, :) = [kit, grp, string(s)]; %#ok<AGROW>
    end
end
end
