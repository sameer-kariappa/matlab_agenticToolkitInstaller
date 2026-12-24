function checkStartupFile(fix)
% Find startup.m files outside matlabroot and offer to disable old SATK lines in them.
import agentSetup.internal.util.*
files = which("startup.m", "-all");
if ischar(files), files = {files}; end
files = files(~startsWith(files, matlabroot));
if isempty(files)
    printOK("No user startup.m: no old setup lines to clean up.");
    return
end
pattern = "satk_initialize|addpath\(.*(agentic|simulink-agentic-toolkit|matlab-agentic-toolkit)";
for k = 1:numel(files)
    f = files{k};
    lines = readlines(f);
    hit = ~startsWith(strtrim(lines), "%") & ~cellfun(@isempty, regexp(lines, pattern, "once"));
    if ~any(hit)
        printOK("startup.m has no old setup lines: " + f);
        continue
    end
    printNote(sprintf("Found %d line(s) from an old manual setup in %s:", nnz(hit), f));
    fprintf("      %s\n", lines(hit));
    if ~fix
        printWarn("FixStartup = false: " + f + " has lines from an old setup. Remove these lines yourself before using the toolkits.");
        continue
    end
    question = sprintf("Comment out the %d old setup line(s) in %s? A backup is saved first.", nnz(hit), f);
    if askChoice("Old setup lines in startup.m", question, ["Yes", "No"], "Yes") ~= "Yes"
        printWarn(f + " still has lines from an old setup. Remove these lines yourself before using the toolkits.");
        continue
    end
    bak = backupFile(f);
    lines(hit) = "% [disabled by agenticMATLAB_setup] " + lines(hit);
    writelines(lines, f);
    printOK("Commented them out. Backup: " + bak);
end
end
