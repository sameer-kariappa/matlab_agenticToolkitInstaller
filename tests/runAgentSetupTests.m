function results = runAgentSetupTests(folder)
%RUNAGENTSETUPTESTS  Run the tests for these scripts.
%
%   runAgentSetupTests()                % every test: tests/unit and tests/integration
%   runAgentSetupTests("unit")          % one subfolder of tests (fast)
%   runAgentSetupTests("integration")   % setupMatlabAgents with a fake installer
%   results = runAgentSetupTests(...)
%
%   The tests never change your real setup: files are written in temporary
%   folders under a fake home folder, and the MatlabAgenticToolkits preferences
%   that setupMatlabAgents saves are restored afterwards. The integration tests
%   need macOS or Linux and ask GitHub for the latest releases.
arguments
    folder (1,1) string = ""
end
here = fileparts(mfilename("fullpath"));
target = here;
if folder ~= "", target = fullfile(here, folder); end
results = runtests(target, IncludeSubfolders=true);
disp(table(results));
fprintf("%d passed, %d failed, %d incomplete.\n", nnz([results.Passed]), nnz([results.Failed]), ...
    nnz([results.Incomplete]));
if nargout == 0, clear results; end
end
