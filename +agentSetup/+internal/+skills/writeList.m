function writeList(file, kits, choices, added, removed, history, base, projectName)
import agentSetup.internal.*
import agentSetup.internal.util.*
isProject = projectName ~= "";
L = strings(0, 1);
if isProject
    L(end+1) = "# MATLAB / Simulink skills for the project " + projectName;
    L(end+1) = "";
    L(end+1) = "Extra MATK / SATK skill groups for this project, on top of your main list (`~/.agents/chosenMatlabSkills.md`).";
    L(end+1) = "Groups marked `Yes (main list)` come from the main list and are always included; change them there.";
    L(end+1) = "Set **Use** to `Yes` for extra groups this project needs, then run `registerMatlabSkills(Scope=""project"")`";
    L(end+1) = "in the project folder: it sets them up for this project for every agent (`.claude/skills`, `.codex/skills`,";
    L(end+1) = "`.github/skills` through the MathWorks installer, and `.cursor/skills` for Cursor).";
else
    L(end+1) = "# MATLAB / Simulink skills for your coding agents";
    L(end+1) = "";
    L(end+1) = "These are the agent skill groups in the MATLAB Agentic Toolkit (MATK) and the Simulink Agentic Toolkit (SATK),";
    L(end+1) = "with the skills in each group. Set **Use** to `Yes` for the groups you want, then run `registerMatlabSkills`";
    L(end+1) = "to set up every skill of each Yes group for all projects and all your coding agents: Claude Code, Codex,";
    L(end+1) = "GitHub Copilot and OpenCode through the MathWorks installer (`~/.claude/skills`, `~/.codex/skills`, `~/.copilot/skills` and OpenCode's),";
    L(end+1) = "and Cursor as copies in `~/.cursor/skills`.";
    L(end+1) = "";
    L(end+1) = "This is your main list. A project can add groups on top of it with its own list in `<project>/.agents/`.";
    L(end+1) = "New groups in a release are added as `No`, and new skills in a Yes group are set up the next time you run";
    L(end+1) = "`registerMatlabSkills`.";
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
L(end+1) = "The toolkits mark these groups as required, so `setupMatlabAgents` and `registerMatlabSkills` always set them up for every project and every agent. Nothing to edit here.";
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

% Editable tables: one row per group, one per toolkit.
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

% Change history, newest first (main list only).
if ~isProject
    L(end+1) = "";
    L(end+1) = "## Change history";
    L(end+1) = "";
    L(end+1) = "Added by `registerMatlabSkills` when a new MATK or SATK release appears, or skills are added or removed. Newest first.";
    L(end+1) = "";
    if isempty(history)
        L(end+1) = "_No changes recorded yet._";
    else
        L = [L(:); history(:)];
    end
end
L(end+1) = "";

fid = fopen(file, "w", "n", "UTF-8");
if fid < 0, error("registerMatlabSkills:write", "Cannot write %s", file); end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, "%s\n", L);
end
