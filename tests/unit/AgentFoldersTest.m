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
        function [out, ok] = resultText(toolkits, rows)
            % What agent.printResults shows for [agent, state] rows.
            agentSetup.internal.toolkit.chosen(toolkits);
            rows(:, 3) = ""; %#ok<NASGU> used in evalc
            [out, ok] = evalc("agentSetup.internal.agent.printResults(rows)");
            out = string(out);
        end

        function f = example()
            if ispc
                f = "C:\Users\<you>\DevAI\bin";
            elseif ismac
                f = "/Users/<you>/DevAI/bin";
            else
                f = "/home/<you>/DevAI/bin";
            end
        end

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
            [out, ok] = AgentFoldersTest.resultText(["matk", "satk"], ["Claude Code", "Not found"; "Cursor", "Not found"]);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(out, "No coding agent was found");
            testCase.verifySubstring(out, "company portal such as DevAI");
            testCase.verifySubstring(out, AgentFoldersTest.example());
            testCase.verifySubstring(out, "agenticMATLAB_setup([""matk"",""satk""],AgentFolders=""<folder>"")");
            testCase.verifyNumElements(agentSetup.internal.logs.warnings(), 1);
        end

        function noteListsOnlyTheMissingAgents(testCase)
            stop = agentSetup.internal.logs.collectWarnings(); %#ok<NASGU>
            [out, ok] = AgentFoldersTest.resultText("matk", ["Claude Code", "Set up"; "Codex", "Not found"; ...
                "GitHub Copilot", "Left out"; "Cursor", "Failed"; "Grok Build", "Not found"]);
            testCase.verifyTrue(ok);
            testCase.verifySubstring(out, "Not found: Codex, Grok Build" + newline);
            testCase.verifyFalse(contains(out, "[WARN]"), "Some agents missing is normal.");
            testCase.verifyFalse(contains(out, "OpenCode"));
            testCase.verifyFalse(any(contains(agentSetup.internal.logs.warnings(), "Codex")));
        end

        function noteRepeatsTheToolkits(testCase)
            rows = ["Claude Code", "Set up"; "Codex", "Not found"];
            testCase.verifySubstring(AgentFoldersTest.resultText("matk", rows), ...
                "agenticMATLAB_setup(""matk"",AgentFolders=""<folder>"")");
            testCase.verifySubstring(AgentFoldersTest.resultText(["matk", "satk", "patk"], rows), ...
                "agenticMATLAB_setup([""matk"",""satk"",""patk""],AgentFolders=""<folder>"")");
        end

        function noteHasAnExampleForThisSystem(testCase)
            out = AgentFoldersTest.resultText("matk", ["Claude Code", "Set up"; "Codex", "Not found"]);
            testCase.verifySubstring(out, "for example " + AgentFoldersTest.example() + ",");
        end

        function noteKeepsTheSavedFolders(testCase)
            % A new AgentFolders value replaces the saved ones.
            agentSetup.internal.agentFolders(testCase.Folder);
            call = "AgentFolders=[""" + testCase.Folder + """,""<folder>""])";
            testCase.verifySubstring(AgentFoldersTest.resultText("matk", ["Claude Code", "Set up"; "Codex", "Not found"]), call);
            testCase.verifySubstring(AgentFoldersTest.resultText("matk", ["Claude Code", "Not found"]), call);
        end

        function noteForOpenCodeHasNoFolder(testCase)
            out = AgentFoldersTest.resultText("matk", ["Claude Code", "Set up"; "OpenCode", "Not found"]);
            testCase.verifySubstring(out, "Have OpenCode? Start it once");
            testCase.verifyFalse(contains(out, "AgentFolders"));
            testCase.verifyFalse(contains(out, "Not found:"));
        end

        function noteForOpenCodeAndOthers(testCase)
            out = AgentFoldersTest.resultText("matk", ["Claude Code", "Set up"; "Codex", "Not found"; ...
                "OpenCode", "Not found"; "Devin", "Not found"]);
            testCase.verifySubstring(out, "Not found: Codex, Devin" + newline);
            testCase.verifySubstring(out, "AgentFolders");
            testCase.verifySubstring(out, "Have OpenCode? Start it once");
        end

        function noNoteWhenNothingIsMissing(testCase)
            out = AgentFoldersTest.resultText("matk", ["Claude Code", "Set up"; "Codex", "Left out"]);
            testCase.verifyFalse(contains(out, ["Not found", "AgentFolders", "OpenCode"]));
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
