function [choices, kits, note] = installerChoices(choices, scope, project, fromMain)
% Bring the choices read from a skills list (skills.readChoices) up to date with the ones
% the MathWorks installer saved, which come first when there are any: someone may have
% changed them with the installer itself.
%   fromMain  keys that come from the main list (project lists): not reported
%   kits      the toolkits (keys) whose groups were taken from the installer
%   note      one line for each toolkit whose groups were different in the list
arguments
    choices containers.Map
    scope (1,1) string
    project (1,1) string
    fromMain (1,:) string = strings(1, 0)
end
import agentSetup.internal.*
kits = strings(1, 0);
note = strings(1, 0);
if ~installer.recordIsCurrent(savedMode()), return; end
r = installer.registration(scope, project);
if ~r.found, return; end
hadList = choices.Count > 0;
kits = r.toolkits;
for kit = toolkit.list(kits)
    required = skills.requiredGroups(kit.short);
    theirs = setdiff(r.groups(r.groups(:, 1) == kit.short, 2).', required);
    listed = string(keys(choices));
    listed = listed(startsWith(listed, lower(kit.short) + "/"));
    yes = listed(arrayfun(@(k) choices(k) == "Yes", listed));
    for key = yes, choices(key) = "No"; end
    for g = theirs, choices(skills.choiceKey(kit.short, g)) = "Yes"; end
    wanted = lower(kit.short) + "/" + theirs;
    yes = setdiff(yes, lower(kit.short) + "/" + required);
    added = extractAfter(setdiff(wanted, [yes, fromMain]), "/");
    gone = extractAfter(setdiff(yes, [wanted, fromMain]), "/");
    if hadList && ~(isempty(added) && isempty(gone))
        parts = strings(1, 0);
        if ~isempty(added), parts(end+1) = "on: " + strjoin(added, ", "); end %#ok<AGROW>
        if ~isempty(gone), parts(end+1) = "off: " + strjoin(gone, ", "); end %#ok<AGROW>
        note(end+1) = "Changed with the MathWorks installer since the last run, " + kit.short + " " + strjoin(parts, "; ") + "."; %#ok<AGROW>
    end
end
end
