function [choices, oldSkills, old] = readChoices(file)
% choices:   map "matk/group" -> "Yes" / "No", from the per-toolkit tables.
% oldSkills: "matk/skill" for every skill the old list showed (used to report changes).
% old:       what the old list showed, for the change history:
%              old.items  "MATK/group/skill" for every skill (global groups included)
%              old.tags   map "MATK" -> release tag in the old release table
% Also reads the older one-row-per-skill format: only its group rows are kept.
import agentSetup.internal.*
import agentSetup.internal.skills.*
import agentSetup.internal.util.*
choices = containers.Map();
oldSkills = strings(1, 0);
old = struct("items", strings(1, 0), "tags", containers.Map());
if ~isfile(file), return; end
kit = "";
kitNames = [toolkit.list().short];             % the toolkits of this run: only their skills are compared
allNames = [toolkit.list(["matk", "satk", "patk"]).short];
shorts = strjoin(allNames, "|");
isGlobal = false;
isKept = false;                        % the choices kept for toolkits that are turned off
for ln = splitlines(string(fileread(file))).'
    if ln == "## Change history", break; end    % the history holds no choices
    tagTok = regexp(ln, "\((" + shorts + ")\)\s*\|\s*\[([^\]]+)\]", "tokens", "once");   % release table row
    if ~isempty(tagTok), old.tags(char(tagTok(1))) = tagTok(2); continue; end
    if startsWith(ln, "## ")
        kit = string(regexp(ln, "\((" + shorts + ")\)", "tokens", "once"));
        if isempty(kit), kit = ""; end
        isGlobal = contains(ln, "Global");
        isKept = startsWith(ln, "## Choices kept");
        continue
    end
    if (kit == "" && ~isGlobal && ~isKept) || ~startsWith(strtrim(ln), "|"), continue; end
    cells = strtrim(split(strip(strtrim(ln), "|"), "|"));
    if numel(cells) < 3 || startsWith(cells(1), "-") || any(cells(1) == ["Group", "Toolkit"]), continue; end
    rowKit = kit;
    if isGlobal || isKept, rowKit = cells(1); end
    if ~any(rowKit == allNames), continue; end
    if isKept                          % | Toolkit | Group | Use |
        choices(choiceKey(rowKit, cells(2))) = ternary(startsWith(lower(cells(3)), "y"), "Yes", "No");
        continue
    end
    skillCell = regexprep(erase(cells(end-1), ["*", "`"]), "\(all skills[^)]*\)", "");   % old format group row
    skills = strtrim(split(skillCell, ","));
    skills = skills(skills ~= "");
    grp = erase(cells(1 + isGlobal), ["*", "`"]);
    if any(rowKit == kitNames)
        oldSkills = [oldSkills, lower(rowKit + "/" + skills.')]; %#ok<AGROW>
        old.items = [old.items, upper(rowKit) + "/" + grp + "/" + skills.'];
    end
    if isGlobal
        % A group listed as global (required) stays Yes if the toolkit no longer marks
        % it required, as MATK-2026.12.a did for matlab-core.
        if ~isKey(choices, choiceKey(rowKit, grp)), choices(choiceKey(rowKit, grp)) = "Yes"; end
        continue
    end
    isOldSkillRow = numel(cells) == 3 && ~contains(cells(2), ",") && ~contains(cells(2), "all skills") ...
        && ~startsWith(cells(1), "**");
    if isOldSkillRow, continue; end   % old format: one row per skill, no group choice
    use = lower(cells(end));
    if startsWith(use, "yes (main")       % project list: comes from the main list
        choices(choiceKey(rowKit, grp)) = "Main";
    else
        choices(choiceKey(rowKit, grp)) = ternary(startsWith(use, "y"), "Yes", "No");
    end
end
end
