classdef ImportsTest < matlab.unittest.TestCase
    % Static check: every function that calls a namespace function imports it.
    % Functions in a namespace, and local functions in the scripts, each need their
    % own import line (an import does not carry over to the next local function),
    % and a missing one only fails when that line runs.

    properties (TestParameter)
        File = ImportsTest.codeFiles()
    end

    methods (Static)
        function files = codeFiles()
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            d = dir(fullfile(root, "+agentSetup", "**", "*.m"));
            files = [fullfile(root, ["setupMatlabAgents.m", "registerMatlabSkills.m", "chooseMatlabSkills.m"]), ...
                string(fullfile({d.folder}, {d.name}))];
            names = erase(extractAfter(files, strlength(root) + 1), ["+agentSetup", "+internal", "+", ".m"]);
            names = matlab.lang.makeValidName(strip(replace(names, ["/", "\"], "_"), "_"));
            files = cell2struct(cellstr(files), cellstr(names), 2);
        end

        function names = utilNames()
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            d = dir(fullfile(root, "+agentSetup", "+internal", "+util", "*.m"));
            [~, names] = fileparts(string({d.name}));
        end
    end

    methods (Test)
        function namespaceCallsAreImported(testCase, File)
            lines = splitlines(string(fileread(File)));
            starts = find(startsWith(lines, "function "));
            names = arrayfun(@(i) string(regexp(lines(i), ...
                '^function\s+(?:\[[^\]]*\]\s*=\s*|\w+\s*=\s*)?(\w+)', "tokens", "once")), starts);
            util = setdiff(ImportsTest.utilNames(), names);    % a local function of the same name wins
            for k = 1:numel(starts)
                last = numel(lines);
                if k < numel(starts), last = starts(k + 1) - 1; end
                seg = lines(starts(k):last);
                code = regexprep(seg, "%.*$", "");              % drop comments
                code(1) = regexprep(code(1), '^function[^)]*\)?', "");
                code = strjoin(code, newline);
                imports = strtrim(seg(startsWith(seg, "import ")));
                for u = util
                    if ~isempty(regexp(code, "(?<![.\w])" + u + "\s*\(", "once"))
                        testCase.verifyTrue(any(imports == "import agentSetup.internal.util.*") || ...
                            any(imports == "import agentSetup.internal.util." + u), ...
                            sprintf("%s: function %s calls %s without importing it.", File, names(k), u));
                    end
                end
                if ~isempty(regexp(code, "(?<![.\w])(json|toml|yaml)\.\w+\(|(?<![.\w])parseAgents\(", "once"))
                    testCase.verifyTrue(any(imports == "import agentSetup.internal.*"), ...
                        sprintf("%s: function %s calls agentSetup.internal without importing it.", File, names(k)));
                end
            end
        end
    end
end
