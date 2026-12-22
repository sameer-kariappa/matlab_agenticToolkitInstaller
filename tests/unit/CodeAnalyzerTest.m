classdef CodeAnalyzerTest < matlab.unittest.TestCase
    % Code Analyzer (checkcode) reports nothing for the scripts, the namespace and
    % the tests. Fix a message, or suppress it on its line with %#ok<ID> and a reason.

    properties (TestParameter)
        File = CodeAnalyzerTest.allFiles()
    end

    methods (Static)
        function files = allFiles()
            root = string(fileparts(fileparts(fileparts(mfilename("fullpath")))));
            d = [dir(fullfile(root, "+agentSetup", "**", "*.m")); dir(fullfile(root, "tests", "**", "*.m"))];
            files = [fullfile(root, ["agenticMATLAB_setup.m", "agenticMATLAB_registerSkills.m", ...
                "setupMatlabAgents.m", "registerMatlabSkills.m"]), ...
                string(fullfile({d.folder}, {d.name}))];
            names = erase(extractAfter(files, strlength(root) + 1), ["+agentSetup", "+internal", "+", ".m"]);
            names = matlab.lang.makeValidName(strip(replace(names, ["/", "\"], "_"), "_"));
            files = cell2struct(cellstr(files), cellstr(names), 2);
        end
    end

    methods (Test)
        function noMessages(testCase, File)
            msgs = checkcode(File);
            text = arrayfun(@(m) sprintf("line %d: %s", m.line, m.message), msgs);
            testCase.verifyEmpty(text, File);
        end
    end
end
