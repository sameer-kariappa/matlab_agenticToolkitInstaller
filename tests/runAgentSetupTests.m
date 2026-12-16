function results = runAgentSetupTests(folder)
%RUNAGENTSETUPTESTS  Run the tests for these scripts.
%
%   runAgentSetupTests()            % every test (tests/unit and, later, tests/integration)
%   runAgentSetupTests("unit")      % one subfolder of tests
%   results = runAgentSetupTests(...)
%
%   The tests never change your real setup: files are written in temporary folders.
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
