classdef ToolkitTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.toolkit (the toolkits argument and its window) and
    % for reading the choices the MathWorks installer saved (tests/fixtures/state.yaml).

    properties (TestParameter)
        Case = struct("one", {{"matk", "matk"}}, "anyCase", {{"SATK", "satk"}}, "alias", {{"polyspace", "patk"}}, ...
            "order", {{["patk", "matk", "matk"], ["matk", "patk"]}}, "all", {{"all", ["matk", "satk", "patk"]}}, ...
            "allAndOne", {{["satk", "All"], ["matk", "satk", "patk"]}})
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods
        function fig = open(testCase, ticked)
            try
                fig = agentSetup.internal.toolkit.window(ticked, "off");
            catch err
                testCase.assumeFail("No windows on this computer: " + err.message);
            end
            testCase.addTeardown(@() delete(fig));
        end

        function useFixture(testCase, edit)
            % The fixture as the installer's state.yaml, after edit(text).
            tmp = string(testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            txt = replace(string(fileread(fullfile(root, "tests", "fixtures", "state.yaml"))), char(13), "");
            agentSetup.internal.util.writeText(fullfile(tmp, "state.yaml"), edit(txt));
            mkdir(fullfile(tmp, "toolkits"));
            had = ispref("MatlabAgenticToolkits", "ToolkitsFolder");
            if had
                testCase.addTeardown(@setpref, "MatlabAgenticToolkits", "ToolkitsFolder", ...
                    getpref("MatlabAgenticToolkits", "ToolkitsFolder"));
            else
                testCase.addTeardown(@rmpref, "MatlabAgenticToolkits", "ToolkitsFolder");
            end
            setpref("MatlabAgenticToolkits", "ToolkitsFolder", char(fullfile(tmp, "toolkits")));
        end
    end

    methods (Test)
        function parses(testCase, Case)
            testCase.verifyEqual(agentSetup.internal.toolkit.parse(Case{1}), Case{2});
        end

        function unknownToolkitErrors(testCase)
            testCase.verifyError(@() agentSetup.internal.toolkit.parse("matlab"), "agenticMATLAB_setup:unknownToolkit");
        end

        function agentInTheWrongPlaceIsExplained(testCase)
            try
                agenticMATLAB_setup("Cursor");
                testCase.verifyFail("No error.");
            catch err
                testCase.verifySubstring(err.message, "Agents=""Cursor""");
            end
        end

        function windowReturnsTheTicks(testCase)
            fig = testCase.open(["matk", "satk"]);
            ticks = arrayfun(@(key) logical(findobj(fig, "Tag", key).Value), ["matk", "satk", "patk"]);
            testCase.verifyEqual(ticks, [true true false]);
            go = findobj(fig, "Tag", "continue");
            go.ButtonPushedFcn(go, []);
            testCase.verifyEqual(fig.UserData, ["matk", "satk"]);
            cancel = findobj(fig, "Tag", "cancel");
            cancel.ButtonPushedFcn(cancel, []);
            testCase.verifyEmpty(fig.UserData);
        end

        function continueNeedsATick(testCase)
            fig = testCase.open("matk");
            go = findobj(fig, "Tag", "continue");
            testCase.verifyEqual(string(go.Enable), "on");
            box = findobj(fig, "Tag", "matk");
            box.Value = false;
            box.ValueChangedFcn(box, []);
            testCase.verifyEqual(string(go.Enable), "off");
        end

        function readsTheUserRecord(testCase)
            % No toolkits in the record (installer v0.4): the ones with groups.
            testCase.useFixture(@(t) t);
            r = agentSetup.internal.installer.registration("user");
            testCase.verifyTrue(r.found);
            testCase.verifyEqual(r.toolkits, ["matk", "satk"]);
            testCase.verifyEqual(r.groups, ["MATK", "matlab-core"; "MATK", "matlab-programming"; "SATK", "model-based-design-core"]);
        end

        function namedToolkitsCount(testCase)
            testCase.useFixture(@(t) replace(t, "        user:" + newline + "            skill-groups:", ...
                "        user:" + newline + "            toolkits:" + newline + "                - polyspace-agentic-toolkit" + ...
                newline + "                - matlab-mcp-server" + newline + "            skill-groups:"));
            testCase.verifyEqual(agentSetup.internal.installer.registration("user").toolkits, "patk");
        end

        function readsOneProject(testCase)
            testCase.useFixture(@(t) replace(t, "    claude-code:", join(["            - path: ""/projects/other""", ...
                "              toolkits: []", "              skill-groups:", "                matlab-agentic-toolkit:", ...
                "                    - radar", "    claude-code:"], newline)));
            r = agentSetup.internal.installer.registration("project", "/projects/demo");
            testCase.verifyEqual(r.groups, ["SATK", "model-based-design-core"]);
            r = agentSetup.internal.installer.registration("project", "/projects/other");
            testCase.verifyEqual(r.groups, ["MATK", "radar"]);
            testCase.verifyEqual(r.toolkits, "matk");
            testCase.verifyFalse(agentSetup.internal.installer.registration("project", "/projects/none").found);
        end

        function noRecord(testCase)
            testCase.useFixture(@(t) extractBefore(t, "agentic-registrations:"));
            testCase.verifyFalse(agentSetup.internal.installer.registration("user").found);
        end
    end
end
