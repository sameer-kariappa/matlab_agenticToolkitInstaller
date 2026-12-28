function results = runAgentSetupTests(folder)
%RUNAGENTSETUPTESTS  Run the tests for these scripts.
%
%   runAgentSetupTests()                % every test: tests/unit and tests/integration
%   runAgentSetupTests("unit")          % one subfolder of tests (fast)
%   runAgentSetupTests("integration")   % agenticMATLAB_setup with a fake installer
%   results = runAgentSetupTests(...)
%
%   The tests never change your real setup: files are written in temporary
%   folders under a fake home folder, and the MatlabAgenticToolkits preferences
%   that agenticMATLAB_setup saves are restored afterwards. The integration tests
%   need macOS or Linux and ask GitHub for the latest releases.
%
%   Incomplete tests were skipped on purpose: they do not apply on this computer
%   (for example the integration tests on Windows, or the tests that need symbolic
%   links). That is expected and not a failure. The runner lists each one with
%   the reason; CI runs them on the other systems. On GitHub Actions the list
%   also goes to the job summary.
arguments
    folder (1,1) string = ""
end
here = fileparts(mfilename("fullpath"));
target = here;
if folder ~= "", target = fullfile(here, folder); end
results = runtests(target, IncludeSubfolders=true);
disp(table(results));
counts = sprintf("%d passed, %d failed, %d incomplete.", nnz([results.Passed]), nnz([results.Failed]), ...
    nnz([results.Incomplete]));
fprintf("%s\n", counts);
skipped = results([results.Incomplete] & ~[results.Failed]);
reasons = arrayfun(@skipReason, skipped);
if ~isempty(skipped)
    fprintf("\nIncomplete means skipped on purpose: these tests do not apply on this computer.\n");
    fprintf("That is expected, not a failure. They run on the other systems in CI.\n");
    for why = unique(reasons, "stable")
        fprintf("\n  %s\n", why);
        fprintf("    - %s\n", string({skipped(reasons == why).Name}));
    end
end
writeJobSummary(counts, skipped, reasons);
if nargout == 0, clear results; end
end

function why = skipReason(result)
% The reason a test gave when it skipped itself (its failed assumption).
why = "Skipped (no reason given).";
records = result.Details.DiagnosticRecord;
for r = records(:).'
    if r.Event == "AssumptionFailed" && ~isempty(r.TestDiagnosticResults)
        why = string(r.TestDiagnosticResults(1).DiagnosticText);
        return
    end
end
end

function writeJobSummary(counts, skipped, reasons)
% On GitHub Actions: the counts, and a table of the skipped tests, on the job's
% summary page.
file = getenv("GITHUB_STEP_SUMMARY");
if file == "", return; end
md = ["### Tests: MATLAB R" + version("-release") + ", " + computer("arch"), "", counts];
if ~isempty(skipped)
    md = [md, "", "**Incomplete** means skipped on purpose: these tests do not apply on this runner. " + ...
        "That is expected, not a failure; they run on the other runners.", "", ...
        "| Skipped test | Why |", "|---|---|", ...
        "| `" + string({skipped.Name}) + "` | " + replace(reasons, "|", "\|") + " |"];
end
fid = fopen(file, "a");
fprintf(fid, "%s\n", md);
fclose(fid);
end
