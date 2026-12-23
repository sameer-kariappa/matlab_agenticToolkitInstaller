classdef AgentFoldersTest < matlab.unittest.TestCase
    % The AgentFolders option: extra folders searched for the agents' commands,
    % saved in the MatlabAgenticToolkits pref (restored afterwards).

    properties
        Folder string
        Command = "fakeagentcmd"
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function keepPreference(testCase)
            saved = missing;
            if ispref("MatlabAgenticToolkits", "AgentFolders")
                saved = getpref("MatlabAgenticToolkits", "AgentFolders");
            end
            testCase.addTeardown(@AgentFoldersTest.restore, saved);
            if ispref("MatlabAgenticToolkits", "AgentFolders")
                rmpref("MatlabAgenticToolkits", "AgentFolders");
            end
        end

        function makeFolder(testCase)
            testCase.Folder = string(testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
            name = testCase.Command + ternary(ispc, ".cmd", "");
            agentSetup.internal.util.writeText(fullfile(testCase.Folder, name), "");
        end
    end

    methods
        function useHome(testCase)
            import matlab.unittest.fixtures.*
            testCase.applyFixture(EnvironmentVariableFixture(ternary(ispc, "USERPROFILE", "HOME"), testCase.Folder));
        end

        function w = whereIs(~, name)
            a = agentSetup.internal.installer.supportedAgents(agentSetup.internal.platform.detect());
            w = string(a([a.name] == name).where);
        end
    end

    methods (Static)
        function restore(saved)
            if ispref("MatlabAgenticToolkits", "AgentFolders")
                rmpref("MatlabAgenticToolkits", "AgentFolders");
            end
            if ~(isscalar(saved) && ismissing(saved))
                setpref("MatlabAgenticToolkits", "AgentFolders", saved);
            end
        end
    end

    methods (Test)
        function noneByDefault(testCase)
            testCase.verifyEmpty(agentSetup.internal.agentFolders());
            testCase.verifyEqual(agentSetup.internal.util.findCommand(testCase.Command), "");
        end

        function savedFolderIsSearched(testCase)
            agentSetup.internal.agentFolders(testCase.Folder);
            testCase.verifyEqual(agentSetup.internal.agentFolders(), testCase.Folder);
            name = testCase.Command + ternary(ispc, ".cmd", "");
            testCase.verifyEqual(agentSetup.internal.util.findCommand(testCase.Command), ...
                string(fullfile(testCase.Folder, name)));
        end

        function emptyClears(testCase)
            agentSetup.internal.agentFolders(testCase.Folder);
            agentSetup.internal.agentFolders([]);
            testCase.verifyFalse(ispref("MatlabAgenticToolkits", "AgentFolders"));
        end

        function missingFoldersAreSkipped(testCase)
            setpref("MatlabAgenticToolkits", "AgentFolders", {char(fullfile(testCase.Folder, "gone")), char(testCase.Folder)});
            testCase.verifyEqual(agentSetup.internal.agentFolders(), testCase.Folder);
        end

        function relativeFolderBecomesFull(testCase)
            testCase.applyFixture(matlab.unittest.fixtures.CurrentFolderFixture(fileparts(testCase.Folder)));
            [~, name] = fileparts(testCase.Folder);
            agentSetup.internal.agentFolders(name);
            testCase.verifyTrue(agentSetup.internal.util.samePath(agentSetup.internal.agentFolders(), testCase.Folder));
        end

        function pathIsNotSearchedWhenAskedNot(testCase)
            shell = ternary(ispc, "cmd", "sh");
            testCase.assumeNotEqual(agentSetup.internal.util.findOnPath(shell), "", "No " + shell + " on the PATH.");
            testCase.verifyNotEqual(agentSetup.internal.util.findCommand(shell), "");
            testCase.verifyEqual(agentSetup.internal.util.findCommand(shell, false), "");
        end

        function installerPathGetsThemFirst(testCase)
            agentSetup.internal.agentFolders(testCase.Folder);
            added = agentSetup.internal.installer.commandFolders("");
            testCase.verifyEqual(added(1), testCase.Folder);
            testCase.verifyFalse(any(agentSetup.internal.installer.commandFolders(testCase.Folder) == testCase.Folder), ...
                "Not added again when already on the PATH.");
        end

        function agentsAreFoundThere(testCase)
            agentSetup.internal.agentFolders(testCase.Folder);
            for a = agentSetup.internal.agent.list()
                cmd = lower(extractBefore(a.Name + " ", " "));        % cursor, grok
                file = fullfile(testCase.Folder, cmd + ternary(ispc, ".cmd", ""));
                agentSetup.internal.util.writeText(file, "");
                testCase.verifyEqual(a.locate(), string(file), a.Name);
            end
        end

        function openCodeIsFoundThere(testCase)
            % OpenCode v2's install script adds an opencode2 alias next to opencode.
            agentSetup.internal.agentFolders(testCase.Folder);
            for cmd = ["opencode2", "opencode"]
                file = fullfile(testCase.Folder, cmd + ternary(ispc, ".cmd", ""));
                agentSetup.internal.util.writeText(file, "");
                testCase.verifyEqual(agentSetup.internal.installer.openCodeCli(), string(file), cmd);
            end
        end

        function openCodeFolderIsAddedToThePath(testCase)
            testCase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture("HOME", testCase.Folder));
            if ispc
                testCase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture("USERPROFILE", testCase.Folder));
            end
            bin = fullfile(testCase.Folder, ".opencode", "bin");
            mkdir(bin);
            added = agentSetup.internal.installer.commandFolders("");
            testCase.verifyTrue(any(arrayfun(@(f) agentSetup.internal.util.samePath(f, bin), added)), ...
                strjoin(added, newline));
        end

        function usualFoldersAreSearchedToo(testCase)
            % Not on the PATH, for example in a MATLAB started from the Dock.
            testCase.useHome();
            bin = fullfile(testCase.Folder, ".local", "bin");
            mkdir(bin);
            file = fullfile(bin, testCase.Command + ternary(ispc, ".cmd", ""));
            agentSetup.internal.util.writeText(file, "");
            testCase.verifyEqual(agentSetup.internal.util.findCommand(testCase.Command), string(file));
        end

        function installerAgentsAreFoundAsTheInstallerDoes(testCase)
            testCase.useHome();
            where = @(name) testCase.whereIs(name);
            for f = [".claude", ".codex", ".copilot"]
                mkdir(fullfile(testCase.Folder, f));
            end
            for name = ["Claude Code", "Codex"]     % a folder alone does not count
                testCase.verifyFalse(startsWith(where(name), testCase.Folder), name);
            end
            testCase.verifyEqual(where("OpenCode"), "");
            mkdir(fullfile(testCase.Folder, ".config", "opencode"));
            testCase.verifyNotEqual(where("OpenCode"), "", "Its settings folder counts.");
            if ismac && agentSetup.internal.util.findCommand("copilot") == ""
                testCase.verifyEqual(where("GitHub Copilot"), "");
                mkdir(fullfile(testCase.Folder, "Library", "Application Support", "Code", "User"));
                testCase.verifyNotEqual(where("GitHub Copilot"), "", "VS Code counts.");
            end
        end

        function noAgentFoundSaysWhatToDo(testCase)
            stop = agentSetup.internal.logs.collectWarnings(); %#ok<NASGU>
            rows = ["Claude Code", "Not found", ""; "Cursor", "Not found", ""];
            agentSetup.internal.toolkit.chosen(["matk", "satk"]);
            out = evalc("ok = agentSetup.internal.agent.printResults(rows);");
            testCase.verifyFalse(ok);
            testCase.verifySubstring(out, "No coding agent was found");
            testCase.verifySubstring(out, "company portal");
            testCase.verifySubstring(out, "agenticMATLAB_setup([""matk"",""satk""],AgentFolders=""<folder>"")");
            testCase.verifyNumElements(agentSetup.internal.logs.warnings(), 1);
            rows(1, 2) = "Set up"; %#ok<NASGU> used in evalc
            out = evalc("ok = agentSetup.internal.agent.printResults(rows);");
            testCase.verifyTrue(ok);
            testCase.verifyFalse(contains(out, "[WARN]"), "Some agents missing is normal.");
            testCase.verifySubstring(out, "AgentFolders");
        end

        function unknownFolderIsRejected(testCase)
            testCase.verifyError(@() agenticMATLAB_setup(AgentFolders=fullfile(testCase.Folder, "gone")), ...
                "MATLAB:validators:mustBeFolder");
            testCase.verifyError(@() agenticMATLAB_registerSkills(AgentFolders=fullfile(testCase.Folder, "gone")), ...
                "MATLAB:validators:mustBeFolder");
        end
    end
end

function v = ternary(c, a, b)
if c, v = a; else, v = b; end
end
