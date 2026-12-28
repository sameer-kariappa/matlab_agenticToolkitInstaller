classdef ParseAgentsTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.parseAgents: what agenticMATLAB_setup(agents)
    % sets up.

    properties (TestParameter)
        AllAgents = {strings(1, 0), "all", "Claude", "Codex", "Copilot", "Claude Code", ...
            "GitHub Copilot", "OpenCode", "opencode", ["Cursor", "Claude"], ["GrokBuild", "Codex"]}
        CursorAndGrok = {"Cursor", "cursor", "GrokBuild", "grokbuild", "Grok Build", "Grok", ["Cursor", "GrokBuild"]}
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function everyAgent(testCase, AllAgents)
            [mode, named] = agentSetup.internal.parseAgents(AllAgents);
            testCase.verifyEqual(mode, "all");
            testCase.verifyEqual(named, any(ismember(lower(AllAgents), ...
                ["claude", "codex", "copilot", "opencode", "claude code", "github copilot"])));
        end

        function cursorAndGrokBuildOnly(testCase, CursorAndGrok)
            [mode, named] = agentSetup.internal.parseAgents(CursorAndGrok);
            testCase.verifyEqual(mode, "Cursor");
            testCase.verifyFalse(named);
        end

        function unknownAgentErrors(testCase)
            testCase.verifyError(@() agentSetup.internal.parseAgents("Gemini"), "agenticMATLAB_setup:unknownAgent");
        end
    end
end
