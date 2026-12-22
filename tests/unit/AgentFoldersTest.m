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
