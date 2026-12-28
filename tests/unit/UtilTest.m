classdef UtilTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.util: small helpers shared by the scripts.

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function ternaryAndPlural(testCase)
            import agentSetup.internal.util.*
            testCase.verifyEqual(ternary(true, "a", "b"), "a");
            testCase.verifyEqual(ternary(false, "a", "b"), "b");
            testCase.verifyEqual(plural(1), "");
            testCase.verifyEqual(plural(0), "s");
            testCase.verifyEqual(plural(2), "s");
        end

        function quoteForShell(testCase)
            testCase.verifyEqual(agentSetup.internal.util.q("/a b/c"), """/a b/c""");
        end

        function tidyPathDropsTrailingSeparator(testCase)
            import agentSetup.internal.util.tidyPath
            if ispc
                testCase.verifyEqual(tidyPath(" C:/Users/a/ "), "C:\Users\a");
                testCase.verifyEqual(tidyPath("C:\"), "C:");
            else
                testCase.verifyEqual(tidyPath(" /Users/a/ "), "/Users/a");
                testCase.verifyEqual(tidyPath("/"), "/");
            end
        end

        function samePathMatchesTextAndLinks(testCase)
            import agentSetup.internal.util.samePath
            d = string(testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
            target = fullfile(d, "real");
            mkdir(target);
            testCase.verifyTrue(samePath(target, target + filesep));
            testCase.verifyFalse(samePath(target, fullfile(d, "other")));
            testCase.verifyFalse(samePath("", target));
            if ~ispc
                link = fullfile(d, "link");
                [st, ~] = system("ln -s " + agentSetup.internal.util.q(target) + " " + agentSetup.internal.util.q(link));
                testCase.assumeEqual(st, 0, "Could not make a symbolic link.");
                testCase.verifyTrue(samePath(link, target));
                testCase.verifyEqual(string(agentSetup.internal.util.javaCanonical(link)), ...
                    string(agentSetup.internal.util.javaCanonical(target)));
            end
        end

        function stripTerminalCodesKeepsText(testCase)
            raw = "a" + char(27) + "[5Gb" + char(27) + "[31mc" + char(27) + "[0m" + char(13);
            testCase.verifyEqual(agentSetup.internal.util.stripTerminalCodes(raw), "a bc");
        end

        function writeTextIsUtf8AndReplaces(testCase)
            d = string(testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
            f = fullfile(d, "x.txt");
            agentSetup.internal.util.writeText(f, "first");
            agentSetup.internal.util.writeText(f, "Grüße " + char(8594));
            fid = fopen(f, "r", "n", "UTF-8");
            txt = string(fread(fid, [1 Inf], "*char"));
            fclose(fid);
            testCase.verifyEqual(txt, "Grüße " + char(8594));
        end

        function writeTextErrorsForMissingFolder(testCase)
            testCase.verifyError(@() agentSetup.internal.util.writeText(fullfile(tempname, "no", "x.txt"), "x"), ...
                "agenticMATLAB_setup:write");
        end

        function backupFileCopiesNextToIt(testCase)
            d = string(testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
            f = fullfile(d, "mcp.json");
            agentSetup.internal.util.writeText(f, "{}");
            b = agentSetup.internal.util.backupFile(f);
            testCase.verifyTrue(startsWith(b, f + ".bak_"));
            testCase.verifyEqual(string(fileread(b)), "{}");
        end

        function homeFolderFollowsEnvironment(testCase)
            d = string(testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder);
            name = agentSetup.internal.util.ternary(ispc, "USERPROFILE", "HOME");
            testCase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture(name, d));
            testCase.verifyEqual(agentSetup.internal.util.homeFolder(), d);
        end

        function findOnPathFindsCommands(testCase)
            import agentSetup.internal.util.*
            testCase.verifyNotEqual(findOnPath(ternary(ispc, "cmd", "ls")), "");
            testCase.verifyEqual(findOnPath("no-such-command-" + string(randi(1e6))), "");
        end
    end
end
