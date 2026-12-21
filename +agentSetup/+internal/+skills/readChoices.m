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
kitNames = [catalog.allToolkits().short];     % Polyspace groups count only when it is included
shorts = strjoin(kitNames, "|");
isGlobal = false;
for ln = splitlines(string(fileread(file))).'
    if ln == "## Change history", break; end    % the history holds no choices
    tagTok = regexp(ln, "\((" + shorts + ")\)\s*\|\s*\[([^\]]+)\]", "tokens", "once");   % release table row
    if ~isempty(tagTok), old.tags(char(tagTok(1))) = tagTok(2); continue; end
    if startsWith(ln, "## ")
        kit = string(regexp(ln, "\((" + shorts + ")\)", "tokens", "once"));
        if isempty(kit), kit = ""; end
        isGlobal = contains(ln, "Global");
        continue
    end
    if (kit == "" && ~isGlobal) || ~startsWith(strtrim(ln), "|"), continue; end
    cells = strtrim(split(strip(strtrim(ln), "|"), "|"));
    if numel(cells) < 3 || startsWith(cells(1), "-") || any(cells(1) == ["Group", "Toolkit"]), continue; end
    rowKit = kit;
    if isGlobal, rowKit = cells(1); end
    if ~any(rowKit == kitNames), continue; end
    skillCell = regexprep(erase(cells(end-1), ["*", "`"]), "\(all skills[^)]*\)", "");   % old format group row
    skills = strtrim(split(skillCell, ","));
    skills = skills(skills ~= "");
    oldSkills = [oldSkills, lower(rowKit + "/" + skills.')]; %#ok<AGROW>
    grp = erase(cells(1 + isGlobal), ["*", "`"]);
    old.items = [old.items, upper(rowKit) + "/" + grp + "/" + skills.'];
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
