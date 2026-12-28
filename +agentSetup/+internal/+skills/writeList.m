function writeList(file, kits, choices, added, removed, history, base, projectName)
import agentSetup.internal.*
import agentSetup.internal.util.*
isProject = projectName ~= "";
L = strings(0, 1);
if isProject
    L(end+1) = "# Agent skills for the project " + projectName;
    L(end+1) = "";
    L(end+1) = "Extra skill groups for this project, on top of your main list (`~/.agents/chosenMatlabSkills.md`).";
    L(end+1) = "Groups marked `Yes (main list)` come from the main list and are always included.";
    L(end+1) = "To change this list, run `agenticMATLAB_registerSkills(Scope=""project"")` in the project folder.";
else
    L(end+1) = "# MATLAB, Simulink and Polyspace skills for your coding agents";
    L(end+1) = "";
    L(end+1) = "The skill groups of your toolkits, and which ones are set up for all projects in all your coding agents.";
    L(end+1) = "To change them, run `agenticMATLAB_registerSkills`. This file is written by that command: changes you";
    L(end+1) = "make here can be lost. A project can add groups with its own list in `<project>/.agents/`.";
    L(end+1) = "";
    L(end+1) = "**Toolkits:** " + strjoin([toolkit.list().product] + " (" + [toolkit.list().short] + ")", ", ");
end
L(end+1) = "";
L(end+1) = "_Last updated: " + string(datetime("now", "Format", "yyyy-MM-dd HH:mm")) + "_";
L(end+1) = "";
L(end+1) = "## Toolkit releases";
L(end+1) = "";
L(end+1) = "| Toolkit | Release | Released | Installed here | Status | Source |";
L(end+1) = "|---|---|---|---|---|---|";
for k = 1:numel(kits)
    kt = kits(k);
    L(end+1) = sprintf("| %s (%s) | [%s](%s) | %s | %s | %s | %s |", kt.name, kt.short, kt.tag, kt.url, ...
        ternary(kt.date == "", "-", kt.date), ternary(kt.installed == "", "-", kt.installed), kt.status, kt.source); %#ok<AGROW>
end
if ~isempty(added) || ~isempty(removed)
    L(end+1) = "";
    L(end+1) = "**Changes since the last update:**";
    if ~isempty(added), L(end+1) = "- New skills: " + strjoin("`" + added + "`", ", "); end
    if ~isempty(removed), L(end+1) = "- No longer in the release: " + strjoin("`" + removed + "`", ", "); end
end

% Required groups: added by the setup scripts at user level for every project.
L(end+1) = "";
L(end+1) = "## Global skills (already included for every project)";
L(end+1) = "";
L(end+1) = "The toolkits mark these groups as required, so they are always set up for every project and every agent.";
L(end+1) = "";
L(end+1) = "| Toolkit | Group | Skills | Use |";
L(end+1) = "|---|---|---|---|";
for k = 1:numel(kits)
    for g = kits(k).groups
        if ~g.required, continue; end
        members = kits(k).skills(kits(k).skills(:, 1) == g.name, 2);
        L(end+1) = sprintf("| %s | **%s** | %s | Yes (global) |", kits(k).short, g.name, ...
            strjoin(members, ", ")); %#ok<AGROW>
    end
end

% The other groups: one row per group, one per toolkit.
for k = 1:numel(kits)
    kt = kits(k);
    L(end+1) = ""; %#ok<AGROW>
    L(end+1) = sprintf("## %s (%s): %s", kt.name, kt.short, kt.tag); %#ok<AGROW>
    L(end+1) = ""; %#ok<AGROW>
    L(end+1) = "| Group | Skills | Use |"; %#ok<AGROW>
    L(end+1) = "|---|---|---|"; %#ok<AGROW>
    for g = kt.groups
        if g.required, continue; end
        members = kt.skills(kt.skills(:, 1) == g.name, 2);
        if isempty(members), continue; end
        use = skills.getChoice(choices, kt.short, g.name);
        if isKey(base, skills.choiceKey(kt.short, g.name)), use = "Yes (main list)"; end
        L(end+1) = sprintf("| **%s** | %s | %s |", g.name, strjoin(members, ", "), use); %#ok<AGROW>
    end
end

% Choices of toolkits that are turned off, so that turning one on again brings them back.
off = setdiff(["MATK", "SATK", "PATK"], [kits.short], "stable");
kept = strings(0, 1);
for key = string(keys(choices))
    part = split(key, "/");
    if any(upper(part(1)) == off) && any(choices(key) == ["Yes", "No"])
        kept(end+1) = sprintf("| %s | %s | %s |", upper(part(1)), part(2), choices(key)); %#ok<AGROW>
    end
end
if ~isempty(kept)
    L = [L(:); ""; "## Choices kept for toolkits that are not set up"; ""; "| Toolkit | Group | Use |"; "|---|---|---|"; kept(:)];
end

% Change history, newest first (main list only).
if ~isProject
    L(end+1) = "";
    L(end+1) = "## Change history";
    L(end+1) = "";
    L(end+1) = "Added by `agenticMATLAB_registerSkills` when a new toolkit release appears, or skills are added or removed. Newest first.";
    L(end+1) = "";
    if isempty(history)
        L(end+1) = "_No changes recorded yet._";
    else
        L = [L(:); history(:)];
    end
end
L(end+1) = "";

fid = fopen(file, "w", "n", "UTF-8");
if fid < 0, error("agenticMATLAB_registerSkills:write", "Cannot write %s", file); end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", L);
end
