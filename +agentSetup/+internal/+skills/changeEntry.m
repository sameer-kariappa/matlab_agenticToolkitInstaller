function E = changeEntry(kits, old, hasHistory)
% New change-history entry (lines), or empty when no release, group or skill changed.
import agentSetup.internal.*
import agentSetup.internal.util.*
E = strings(0, 1);
if any(startsWith([kits.tag], "("))
    printInfo("A toolkit version is not known: the change history is not updated.");
    return
end
isBaseline = ~hasHistory || isempty(old.items);
stamp = string(datetime("now", "Format", "yyyy-MM-dd HH:mm"));
headline = strings(1, 0);              % short summary for the entry title
for k = 1:numel(kits)
    kt = kits(k);
    now_ = kt.short + "/" + kt.skills(:, 1).' + "/" + kt.skills(:, 2).';
    oldKit = old.items(startsWith(old.items, kt.short + "/"));
    prevTag = "";
    if isKey(old.tags, char(kt.short)), prevTag = string(old.tags(char(kt.short))); end

    if isBaseline
        E(end+1, 1) = sprintf("#### %s: %s%s", kt.short, kt.tag, skills.releasedText(kt)); %#ok<AGROW>
        E(end+1, 1) = sprintf("- Baseline: %d skill groups, %d skills.", numel(unique(kt.skills(:, 1))), size(kt.skills, 1)); %#ok<AGROW>
        E(end+1, 1) = ""; %#ok<AGROW>
        headline(end+1) = kt.tag; %#ok<AGROW>
        continue
    end

    newGroups = setdiff(unique(kt.skills(:, 1)).', skills.groupsOf(oldKit));
    goneGroups = setdiff(skills.groupsOf(oldKit), unique(kt.skills(:, 1)).');
    addedSkills = setdiff(now_, oldKit);
    goneSkills = setdiff(oldKit, now_);
    tagChanged = prevTag ~= "" && prevTag ~= kt.tag;
    if ~tagChanged && isempty(addedSkills) && isempty(goneSkills)
        continue
    end

    if tagChanged
        E(end+1, 1) = sprintf("#### %s: %s -> %s%s", kt.short, prevTag, kt.tag, skills.releasedText(kt)); %#ok<AGROW>
        headline(end+1) = kt.tag; %#ok<AGROW>
    elseif isempty(oldKit)
        E(end+1, 1) = sprintf("#### %s: %s (toolkit added)", kt.short, kt.tag); %#ok<AGROW>
        headline(end+1) = kt.tag; %#ok<AGROW>
    else
        E(end+1, 1) = sprintf("#### %s: %s (skills changed within the release)", kt.short, kt.tag); %#ok<AGROW>
        headline(end+1) = kt.short + " skill changes"; %#ok<AGROW>
    end
    E(end+1, 1) = "- Installed here: " + ternary(kt.installed == "", "-", kt.installed) + " (" + kt.status + ")"; %#ok<AGROW>
    if ~isempty(newGroups), E(end+1, 1) = "- New groups: " + strjoin("`" + newGroups + "`", ", "); end %#ok<AGROW>
    if ~isempty(goneGroups), E(end+1, 1) = "- Removed groups: " + strjoin("`" + goneGroups + "`", ", "); end %#ok<AGROW>
    E = [E; skills.perGroup("New skills", addedSkills)]; %#ok<AGROW>
    E = [E; skills.perGroup("Removed skills", goneSkills)]; %#ok<AGROW>
    if isempty(addedSkills) && isempty(goneSkills)
        E(end+1, 1) = "- No skill or group changes."; %#ok<AGROW>
    end
    E(end+1, 1) = ""; %#ok<AGROW>
end

if isempty(E)
    printOK("No new releases and no skill changes: nothing added to the change history.");
    return
end
printOK(ternary(isBaseline, "Baseline added to the change history.", ...
    "Added to the change history: " + strjoin(headline, ", ")));
for k = 1:numel(E)
    if E(k) ~= "", fprintf("      %s\n", E(k)); end
end
E = ["### " + stamp + ": " + ternary(isBaseline, "baseline ", "") + strjoin(headline, ", "); ""; E];
end
