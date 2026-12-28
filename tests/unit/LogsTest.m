classdef LogsTest < matlab.unittest.TestCase
    % Tests for the log files (agentSetup.internal.logs) and the archive of older
    % installers (agentSetup.internal.installer.swapIn), in a temporary home folder.

    properties
        Home string
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function makeHome(testCase)
            import matlab.unittest.fixtures.*
            testCase.Home = testCase.applyFixture(TemporaryFolderFixture).Folder;
            testCase.applyFixture(EnvironmentVariableFixture(agentSetup.internal.util.ternary(ispc, "USERPROFILE", "HOME"), testCase.Home));
        end
    end

    methods
        function exe = fakeInstaller(testCase, name, versionLine)
            % A script that prints versionLine, as the installer's version command does.
            testCase.assumeFalse(ispc, "The fake installer is a shell script.");
            exe = string(fullfile(testCase.Home, name));
            agentSetup.internal.util.writeText(exe, "#!/bin/sh" + newline + versionLine + newline);
            system("chmod +x '" + exe + "'");
        end

        function names = archived(testCase)
            d = dir(fullfile(testCase.Home, "archive"));
            names = string({d(~[d.isdir]).name});
        end
    end

    methods (Test)
        function plainText(testCase)
            raw = sprintf("[\bWarning: x]\b\n\x1B[32mgreen\x1B[0m\n10%%\r20%%\r100%%\nwindows\r\nend [a]");
            testCase.verifyEqual(agentSetup.internal.logs.clean(raw), ...
                sprintf("Warning: x\ngreen\n100%%\nwindows\nend [a]"));
        end

        function oneLogForNestedRuns(testCase)
            import agentSetup.internal.*
            outer = logs.start("outer"); %#ok<NASGU> the log ends when it is cleared
            file = logs.activeFile();
            testCase.verifyTrue(startsWith(file, logs.folder()));
            testCase.verifyEmpty(logs.start("inner"));
            fprintf("text of the run é\n");
            clear outer
            testCase.verifySubstring(string(fileread(file)), "text of the run é");
            testCase.verifyEqual(logs.activeFile(), "");
            second = logs.start("outer"); %#ok<NASGU> perhaps in the same second
            testCase.verifyNotEqual(logs.activeFile(), file);
            clear second
        end

        function yourDiaryGoesOn(testCase)
            import agentSetup.internal.*
            mine = fullfile(testCase.Home, "mine.txt");
            oldFile = get(0, "DiaryFile");
            testCase.addTeardown(@() set(0, "DiaryFile", oldFile));
            testCase.addTeardown(@() diary("off"));
            diary(mine);
            fprintf("before the run\n");
            stop = logs.start("run"); %#ok<NASGU> the log ends when it is cleared
            fprintf("during the run\n");
            clear stop
            fprintf("after the run\n");
            testCase.verifyEqual(string(get(0, "Diary")), "on");
            diary off
            txt = string(fileread(mine));
            at = cellfun(@(t) strfind(txt, t), {'before the run', 'during the run', 'after the run'});
            testCase.verifyTrue(issorted(at));
        end

        function noFolderOnlyWarns(testCase)
            import agentSetup.internal.*
            util.writeText(util.setupFolder(), "a file where the folder should be");
            out = evalc("stop = logs.start(""run"");");
            testCase.verifySubstring(out, "No log file is saved");
            testCase.verifyEmpty(stop);
            testCase.verifyEqual(logs.activeFile(), "");
        end

        function warningsAreKeptForTheEnd(testCase)
            import agentSetup.internal.*
            evalc("util.printWarn(""before the run"");");
            stop = logs.collectWarnings(); %#ok<NASGU> the list ends when it is cleared
            testCase.verifyEmpty(logs.collectWarnings(), "One list for nested runs.");
            testCase.verifySubstring(evalc("logs.printWarnings();"), "No warnings.");
            logs.warnings("step", "Step 1");
            evalc("util.printWarn([""two"", ""lines""]);");
            logs.warnings("step", "Step 2");
            evalc("util.printWarn(""two lines"");");
            logs.warnings("step", "");
            evalc("util.printWarn(""100% other"");");
            testCase.verifyEqual(logs.warnings(), ["Step 1: two lines", "100% other"]);
            testCase.verifySubstring(evalc("logs.printWarnings();"), "Warnings (2)");
            clear stop
            testCase.verifyEmpty(logs.warnings());
        end

        function installerRunsWithoutTerminalQuestions(testCase)
            testCase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture("TERM", "xterm"));
            exe = testCase.fakeInstaller("tool", "echo ""v1.2-$TERM""");
            testCase.verifyEqual(agentSetup.internal.installer.programVersion(exe), "v1.2-dumb");
            [~, out] = agentSetup.internal.installer.run(exe, "status");
            testCase.verifySubstring(string(out), "v1.2-dumb");
            testCase.verifyEqual(string(getenv("TERM")), "xterm", "Put back.");
        end

        function olderInstallerIsKept(testCase)
            exe = testCase.fakeInstaller("tool", "echo tool v0.4.1");
            new = testCase.fakeInstaller("new-tool", "echo tool v0.5.0");
            kept = agentSetup.internal.installer.swapIn(new, exe);
            testCase.verifyEqual(testCase.archived(), "tool-v0.4.1");
            testCase.verifyEqual(agentSetup.internal.installer.programVersion(kept), "v0.4.1", "It still runs.");
            testCase.verifyEqual(agentSetup.internal.installer.programVersion(exe), "v0.5.0");
            testCase.verifyFalse(isfile(new));
        end

        function sameVersionIsNotKept(testCase)
            exe = testCase.fakeInstaller("tool", "echo tool v0.5.0");
            kept = agentSetup.internal.installer.swapIn(testCase.fakeInstaller("new-tool", "echo tool v0.5.0"), exe);
            testCase.verifyEqual(kept, "");
            testCase.verifyEmpty(testCase.archived());
        end

        function unknownVersionIsKeptByDate(testCase)
            exe = testCase.fakeInstaller("tool", "exit 1");
            agentSetup.internal.installer.swapIn(testCase.fakeInstaller("new-tool", "echo tool v0.5.0"), exe);
            testCase.verifyMatches(testCase.archived(), "^tool-\d{4}-\d\d-\d\d_\d{6}$");
        end

        function firstDownload(testCase)
            exe = fullfile(testCase.Home, "tool");
            kept = agentSetup.internal.installer.swapIn(testCase.fakeInstaller("new-tool", "echo tool v0.5.0"), exe);
            testCase.verifyEqual(kept, "");
            testCase.verifyTrue(isfile(exe));
        end
    end
end
