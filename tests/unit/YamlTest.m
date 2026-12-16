classdef YamlTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.yaml.listItems, the minimal reader for the
    % installer's state.yaml (tests/fixtures/state.yaml).

    properties
        Items string
    end

    methods (TestClassSetup)
        function readFixture(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
            testCase.Items = agentSetup.internal.yaml.listItems(fileread(fullfile(root, "tests", "fixtures", "state.yaml")));
        end
    end

    methods
        function v = valuesAt(testCase, path)
            v = testCase.Items(testCase.Items(:, 1) == path, 2).';
        end
    end

    methods (Test)
        function userSkillGroups(testCase)
            p = "agentic-registrations/agent-skills/user/skill-groups/";
            testCase.verifyEqual(testCase.valuesAt(p + "matlab-agentic-toolkit"), ["matlab-core", "matlab-programming"]);
            testCase.verifyEqual(testCase.valuesAt(p + "simulink-agentic-toolkit"), "model-based-design-core");
            testCase.verifyEqual(testCase.valuesAt("agentic-registrations/agent-skills/user/directories"), ".claude");
        end

        function serverExtensions(testCase)
            ext = testCase.valuesAt("mcp-servers/matlab/extensions");
            testCase.verifyEqual(ext, ["path: toolkits/matlab-agentic-toolkit/tools-catalog/matlab-core/tools.json", ...
                "path: toolkits/simulink-agentic-toolkit/tools/tools.json"]);
        end

        function perAgentArgs(testCase)
            testCase.verifyEqual(testCase.valuesAt("agentic-registrations/claude-code/user/mcp-servers/matlab/args"), ...
                ["--extension-file", "/example/tools.json"]);
        end

        function projectEntries(testCase)
            testCase.verifyEqual(testCase.valuesAt("agentic-registrations/agent-skills/project"), "path: /projects/demo");
        end

        function commentsBlankLinesAndScalarsAreSkipped(testCase)
            items = agentSetup.internal.yaml.listItems("# note" + newline + newline + "a:" + newline + ...
                "    b: 1" + newline + "    c:" + newline + "        - x" + newline + "d: 2");
            testCase.verifyEqual(items, ["a/c", "x"]);
        end

        function emptyTextHasNoItems(testCase)
            testCase.verifySize(agentSetup.internal.yaml.listItems(""), [0, 2]);
        end
    end
end
