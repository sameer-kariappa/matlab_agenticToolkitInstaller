function c = syncMarkedCopies(target, wanted, toolkitsRoot, oldMarkers, replaceCopies, label)
% The installer's refresh, for the agents these scripts set up (label is the
% agent's name in the output): delete every copy in target that carries the marker
% (or one of oldMarkers), then copy the wanted skills ([kit, group, name] rows)
% again from the installed toolkits and add an empty marker file, as the installer
% does. Folders without a marker are never deleted: one in the way of a wanted
% skill is left alone, or with replaceCopies moved to target/../skills-backup.
% Returns the counts removed, copied, skipped and replaced.
import agentSetup.internal.skills.*
import agentSetup.internal.util.*
marker = agentSetup.internal.skills.marker();
fprintf("\n  %s: %s\n", label, target);
c = struct("removed", 0, "copied", 0, "skipped", 0, "replaced", 0);
if ~isfolder(target), mkdir(target); end
for name = markedFolders(target, [marker, oldMarkers])
    rmdir(fullfile(target, name), "s");
    c.removed = c.removed + 1;
end
backupDir = fullfile(fileparts(target), "skills-backup", char(datetime("now", "Format", "yyyyMMdd_HHmmss")));
for k = 1:size(wanted, 1)
    name = wanted(k, 3);
    src = fullfile(toolkitsRoot, kitRepo(wanted(k, 1)), "skills-catalog", wanted(k, 2), name);
    dst = fullfile(target, name);
    if isfolder(dst) || isfile(dst)
        if ~replaceCopies
            fprintf("    ! %-44s a folder not made by this setup is in the way: left alone\n", name);
            c.skipped = c.skipped + 1;
            continue
        end
        if ~isfolder(backupDir), mkdir(backupDir); end
        movefile(dst, fullfile(backupDir, name));
        fprintf("    ~ %-44s a folder not made by this setup was moved to the backup folder\n", name);
        c.replaced = c.replaced + 1;
    end
    [ok, msg] = copyfile(src, dst);
    if ~ok
        error("agenticMATLAB_registerSkills:copyFailed", "Could not copy %s to %s:\n%s", src, dst, msg);
    end
    fclose(fopen(fullfile(dst, marker), "w"));   % empty, like the installer's own marker
    c.copied = c.copied + 1;
end
printOK(sprintf("%d skill%s copied (%d earlier cop%s deleted first).", c.copied, plural(c.copied), ...
    c.removed, ternary(c.removed == 1, "y", "ies")));
if c.replaced > 0
    printInfo("Folders moved aside: " + backupDir);
end
if c.skipped > 0
    printWarn(sprintf("%d skill%s not copied because a folder of the same name is in the way (ReplaceSkillCopies=false).", ...
        c.skipped, plural(c.skipped)));
end
end
