classdef AgentTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.agent: the agents these scripts set up
    % themselves (Cursor, Grok Build). Every test runs for every agent in
    % agent.list, so a new agent class is tested as soon as it is listed.

    properties (TestParameter)
        AgentObj = AgentTest.agents()
    end

    properties
        Home string
    end

    methods (Static)
        function s = agents()
            % Test parameters are made before the path fixture applies.
            if isempty(which("agentSetup.internal.agent.list"))
                addpath(fileparts(fileparts(fileparts(mfilename("fullpath")))));
            end
            L = agentSetup.internal.agent.list();
            s = struct();
            for a = L
                s.(a.Key) = a;
            end
        end
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function makeFakeHome(testCase)
            import matlab.unittest.fixtures.*
            testCase.Home = testCase.applyFixture(TemporaryFolderFixture).Folder;
            testCase.applyFixture(EnvironmentVariableFixture( ...
                agentSetup.internal.util.ternary(ispc, "USERPROFILE", "HOME"), testCase.Home));
        end
    end

    methods (Test)
        function listIsConsistent(testCase)
            L = agentSetup.internal.agent.list();
            testCase.verifyNotEmpty(L);
            for p = ["Name", "Arg", "Key", "Folder"]
                values = arrayfun(@(a) string(a.(p)), L);
                testCase.verifyEqual(numel(unique(lower(values))), numel(L), p + " must differ between agents.");
            end
            spellings = lower([[L.Arg], [L.Aliases]]);
            testCase.verifyEqual(numel(unique(spellings)), numel(spellings), "Each argument spelling names one agent.");
            testCase.verifyEmpty(intersect(spellings, ["claude", "codex", "copilot", "all"]), ...
                "Arguments must not clash with the installer's agents.");
            for a = L
                testCase.verifyTrue(isvarname(a.Key), a.Name + ": Key is a field name in the results.");
            end
        end

        function argumentsSelectScriptMode(testCase, AgentObj)
            for spelling = [AgentObj.Arg, AgentObj.Aliases, lower(AgentObj.Arg)]
                testCase.verifyEqual(agentSetup.internal.parseAgents(spelling), "Cursor", spelling);
            end
        end

        function foldersUnderRoot(testCase, AgentObj)
            testCase.verifyEqual(AgentObj.mcpFile(testCase.Home), ...
                string(fullfile(testCase.Home, AgentObj.Folder, AgentObj.McpFileName)));
            testCase.verifyEqual(AgentObj.skillsFolder("/proj"), string(fullfile("/proj", AgentObj.Folder, "skills")));
        end

        function locateReturnsText(testCase, AgentObj)
            where = AgentObj.locate();
            testCase.verifyClass(where, "string");
            testCase.verifySize(where, [1 1]);
        end

        function mcpServerRoundTrip(testCase, AgentObj)
            file = AgentObj.mcpFile(testCase.Home);
            server = string(fullfile(testCase.Home, "bin", "matlab-mcp-core-server"));
            args = ["--extension-file", "/x/tools.json"];
            [ok, ~] = AgentObj.checkServer(file, "matlab", server);
            testCase.verifyFalse(ok, "No file yet.");
            testCase.verifyEqual(AgentObj.setServer(file, "matlab", server, args), "added");
            testCase.verifyEqual(AgentObj.setServer(file, "matlab", server, args), "already");
            [ok, detail] = AgentObj.checkServer(file, "matlab", server);
            testCase.verifyTrue(ok, detail);
            [result, msg] = AgentObj.setServer(file, "matlab", server + "2", args);
            testCase.verifyEqual(result, "updated");
            testCase.verifySubstring(msg, "Backup");
            testCase.verifyFalse(AgentObj.checkServer(file, "matlab", server), "Now points elsewhere.");
        end

        function manualEntryRuns(testCase, AgentObj)
            % Printed when setServer fails; must not error.
            testCase.verifyWarningFree(@() AgentObj.printManualEntry("f", "matlab", "/x/server", ["--a", "b"]));
        end

        function grokFoundInItsBinFolder(testCase)
            g = agentSetup.internal.agent.GrokBuild;
            testCase.assumeEqual(agentSetup.internal.util.findOnPath("grok"), "", "A real grok command is on the PATH, which hides the fake one.");
            testCase.verifyEqual(g.locate(), "");
            exe = fullfile(testCase.Home, ".grok", "bin", agentSetup.internal.util.ternary(ispc, "grok.exe", "grok"));
            mkdir(fileparts(exe));
            fclose(fopen(exe, "w"));
            testCase.verifyEqual(g.locate(), string(exe));
        end

        function cursorFoundInUserApplications(testCase)
            testCase.assumeTrue(ismac, "Tests where Cursor is installed on macOS (~/Applications).");
            testCase.assumeFalse(isfolder("/Applications/Cursor.app"), "Cursor is installed in /Applications on this Mac, which is looked at first: ~/Applications cannot be tested.");
            app = fullfile(testCase.Home, "Applications", "Cursor.app");
            mkdir(app);
            testCase.verifyEqual(agentSetup.internal.agent.Cursor().locate(), string(app));
        end
    end
end
