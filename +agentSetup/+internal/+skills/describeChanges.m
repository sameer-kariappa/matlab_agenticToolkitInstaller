function [summary, details] = describeChanges(kits, old)
% For the skills window: summary line and detail lines: releases, groups and skills that changed
% since chosenMatlabSkills.md was last written.
import agentSetup.internal.*
import agentSetup.internal.util.*
details = strings(0, 1);
if isempty(old.items)
    summary = "No earlier list to compare with, so no changes are shown.";
    return
end
parts = strings(1, 0);
for k = 1:numel(kits)
    kt = kits(k);
    now_ = kt.short + "/" + kt.skills(:, 1).' + "/" + kt.skills(:, 2).';
    oldKit = old.items(startsWith(old.items, kt.short + "/"));
    prevTag = "";
    if isKey(old.tags, char(kt.short)), prevTag = string(old.tags(char(kt.short))); end
    tagChanged = prevTag ~= "" && prevTag ~= kt.tag;
    addedSkills = setdiff(now_, oldKit);
    goneSkills = setdiff(oldKit, now_);
    newGroups = setdiff(skills.groupsOf(now_), skills.groupsOf(oldKit));
    goneGroups = setdiff(skills.groupsOf(oldKit), skills.groupsOf(now_));

    bits = strings(1, 0);
    if tagChanged, bits(end+1) = prevTag + " -> " + kt.tag; end %#ok<AGROW>
    if ~isempty(newGroups), bits(end+1) = countText(numel(newGroups), "new group"); end %#ok<AGROW>
    if ~isempty(goneGroups), bits(end+1) = countText(numel(goneGroups), "removed group"); end %#ok<AGROW>
    if ~isempty(addedSkills), bits(end+1) = countText(numel(addedSkills), "new skill"); end %#ok<AGROW>
    if ~isempty(goneSkills), bits(end+1) = countText(numel(goneSkills), "removed skill"); end %#ok<AGROW>
    if isempty(bits), continue; end
    parts(end+1) = kt.short + ": " + strjoin(bits, ", "); %#ok<AGROW>

    details(end+1, 1) = kt.short + ternary(tagChanged, ": " + prevTag + " -> " + kt.tag, ...
        ": " + kt.tag + ternary(isempty(oldKit), " (toolkit added)", " (same release)")); %#ok<AGROW>
    if ~isempty(newGroups), details(end+1, 1) = "- New groups: " + strjoin(newGroups, ", "); end %#ok<AGROW>
    if ~isempty(goneGroups), details(end+1, 1) = "- Removed groups: " + strjoin(goneGroups, ", "); end %#ok<AGROW>
    details = [details; erase(skills.perGroup("New skills", addedSkills), "`")]; %#ok<AGROW>
    details = [details; erase(skills.perGroup("Removed skills", goneSkills), "`")]; %#ok<AGROW>
    details(end+1, 1) = ""; %#ok<AGROW>
end
if isempty(parts)
    summary = "No changes since this list was last updated.";
else
    summary = "Changes since this list was last updated: " + strjoin(parts, "; ") + ...
        ". Click the info button for the skills.";
    details = details(1:end-1);        % drop the trailing blank line
end
end

function s = countText(n, what)
import agentSetup.internal.util.*
s = sprintf("%d %s%s", n, what, plural(n));
end
