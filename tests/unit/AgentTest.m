classdef AgentTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.agent: the agents these scripts set up
    % themselves (Cursor, Grok Build, Devin). Every test runs for every agent in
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
            if ispc   % Devin's folders on Windows, kept in the fake home too
                testCase.applyFixture(EnvironmentVariableFixture("APPDATA", fullfile(testCase.Home, "AppData", "Roaming")));
                testCase.applyFixture(EnvironmentVariableFixture("LOCALAPPDATA", fullfile(testCase.Home, "AppData", "Local")));
            end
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
            % In the home folder (most in <Folder>, Devin in ~/.config/devin); in a
            % project always in <Folder>.
            file = AgentObj.mcpFile(testCase.Home);
            testCase.verifyTrue(startsWith(file, string(testCase.Home)), file);
            testCase.verifyTrue(endsWith(file, filesep + AgentObj.McpFileName), file);
            skills = AgentObj.skillsFolder(testCase.Home);
            testCase.verifyTrue(startsWith(skills, string(testCase.Home)) && endsWith(skills, filesep + "skills"), skills);
            testCase.verifyEqual(AgentObj.skillsFolder("/proj"), string(fullfile("/proj", AgentObj.Folder, "skills")));
            testCase.verifyTrue(startsWith(AgentObj.homeFolderText(), ["~/", "%APPDATA%"]), AgentObj.homeFolderText());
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

        function oneServerIsRemovedOthersStay(testCase, AgentObj)
            % As for Polyspace: a second server, here without arguments.
            file = AgentObj.mcpFile(testCase.Home);
            AgentObj.setServer(file, "matlab", "/x/matlab", ["--a", "b"]);
            testCase.verifyEqual(AgentObj.setServer(file, "polyspace", "/x/polyspace", strings(1, 0)), "added");
            testCase.verifyEqual(AgentObj.setServer(file, "polyspace", "/x/polyspace", strings(1, 0)), "already");
            [ok, msg] = AgentObj.removeServer(file, "polyspace");
            testCase.verifyTrue(ok, msg);
            testCase.verifySubstring(msg, "Backup");
            testCase.verifyFalse(AgentObj.checkServer(file, "polyspace", "/x/polyspace"));
            testCase.verifyTrue(AgentObj.checkServer(file, "matlab", "/x/matlab"));
            testCase.verifyEqual(AgentObj.setServer(file, "matlab", "/x/matlab", ["--a", "b"]), "already", "Unchanged.");
        end

        function manualEntryRuns(testCase, AgentObj)
            % Printed when setServer fails; must not error.
            testCase.verifyWarningFree(@() AgentObj.printManualEntry("f", "matlab", "/x/server", ["--a", "b"]));
        end

        function grokFoundInItsBinFolder(testCase)
            g = agentSetup.internal.agent.GrokBuild;
            testCase.assumeEqual(agentSetup.internal.util.findCommand("grok"), "", "A real grok command is on the PATH, which hides the fake one.");
            testCase.verifyEqual(g.locate(), "");
            exe = fullfile(testCase.Home, ".grok", "bin", agentSetup.internal.util.ternary(ispc, "grok.exe", "grok"));
            mkdir(fileparts(exe));
            fclose(fopen(exe, "w"));
            testCase.verifyEqual(g.locate(), string(exe));
        end

        function devinFoldersInConfigFolder(testCase)
            d = agentSetup.internal.agent.Devin;
            if ispc
                config = fullfile(testCase.Home, "AppData", "Roaming", "devin");
            else
                config = fullfile(testCase.Home, ".config", "devin");
            end
            testCase.verifyEqual(d.mcpFile(testCase.Home), string(fullfile(config, "mcp_config.json")));
            testCase.verifyEqual(d.skillsFolder(testCase.Home), string(fullfile(config, "skills")));
        end

        function devinMcpEntryKeepsOtherServers(testCase)
            d = agentSetup.internal.agent.Devin;
            file = d.mcpFile(testCase.Home);
            mkdir(fileparts(file));
            agentSetup.internal.util.writeText(file, ...
                "{" + newline + "  ""mcpServers"": {" + newline + "    ""other"": { ""command"": ""/x/other"" }" + newline + "  }" + newline + "}" + newline);
            testCase.verifyEqual(d.setServer(file, "matlab", "/x/matlab-mcp-core-server", "--a"), "added");
            servers = jsondecode(fileread(file)).mcpServers;
            testCase.verifyEqual(sort(string(fieldnames(servers)))', ["matlab", "other"]);
            testCase.verifyEqual(string(servers.other.command), "/x/other");
        end

        function devinFoundWhereItsScriptInstalls(testCase)
            testCase.assumeEmpty(agentSetup.internal.agentFolders(), "AgentFolders are set, which are looked at first.");
            if ispc
                exe = fullfile(testCase.Home, "AppData", "Local", "devin", "bin", "devin.exe");
            else
                exe = fullfile(testCase.Home, ".local", "bin", "devin");
            end
            mkdir(fileparts(exe));
            fclose(fopen(exe, "w"));
            testCase.verifyEqual(agentSetup.internal.agent.Devin().locate(), string(exe));
        end

        function devinDesktopOnlyFoundInApp(testCase)
            % Devin Desktop alone: its own copy of the agent, inside the app.
            testCase.assumeTrue(ismac, "Tests where Devin Desktop is installed on macOS (~/Applications).");
            testCase.assumeEqual(agentSetup.internal.util.findCommand("devin"), "", "A devin command is on the PATH, which is looked at first.");
            testCase.assumeFalse(isfolder("/Applications/Devin.app"), "Devin Desktop is installed in /Applications on this Mac, which is looked at first: ~/Applications cannot be tested.");
            testCase.assumeEmpty(agentSetup.internal.agentFolders(), "AgentFolders are set, which are looked at first.");
            d = agentSetup.internal.agent.Devin;
            testCase.verifyEqual(d.locate(), "");
            exe = fullfile(testCase.Home, "Applications", "Devin.app", "Contents", "Resources", "app", ...
                "extensions", "windsurf", "devin", "bin", "devin");
            mkdir(fileparts(exe));
            fclose(fopen(exe, "w"));
            testCase.verifyEqual(d.locate(), string(exe));
        end

        function devinRemindNamesAllImports(testCase)
            d = agentSetup.internal.agent.Devin;
            testCase.verifyEmpty(evalc("d.remind(testCase.Home)"), "No other agent's skills: nothing to say.");
            mkdir(fullfile(testCase.Home, ".claude", "skills"));
            out = evalc("d.remind(testCase.Home)");
            testCase.verifySubstring(out, "Claude Code");
            testCase.verifySubstring(out, "read_config_from");
            for key = ["claude", "cursor", "codex", "copilot"]
                testCase.verifySubstring(out, """" + key + """: false", "All four imports are named.");
            end
            testCase.verifySubstring(out, string(fullfile(fileparts(d.mcpFile(testCase.Home)), "config.json")));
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
