classdef PolyspaceTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.polyspace.findInstall and report, with fake Polyspace
    % installations in a temporary folder.

    properties
        Dir string
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function hideRealPolyspace(testCase)
            import matlab.unittest.fixtures.*
            testCase.Dir = string(agentSetup.internal.util.javaCanonical( ...
                testCase.applyFixture(TemporaryFolderFixture).Folder));
            testCase.applyFixture(EnvironmentVariableFixture("PATH", testCase.Dir));
            testCase.applyFixture(EnvironmentVariableFixture("MW_MCP_SERVER_POLYSPACE_ROOT", ""));
        end
    end

    methods
        function root = install(testCase, folder, release, commands)
            root = fullfile(testCase.Dir, folder);
            bin = fullfile(root, "polyspace", "bin");
            mkdir(bin);
            for c = commands
                fclose(fopen(fullfile(bin, c + agentSetup.internal.util.ternary(ispc, ".exe", "")), "w"));
            end
            agentSetup.internal.util.writeText(fullfile(root, "VersionInfo.xml"), "<release>" + release + "</release>");
        end
    end

    methods (Test)
        function notFound(testCase)
            % A MATLAB installation has polyspace/bin with helper commands only.
            testCase.install("Polyspace_like_MATLAB", "R2026b", ["polyspace-pack", "polyspace-unpack"]);
            info = agentSetup.internal.polyspace.findInstall(testCase.Dir);
            testCase.verifyEqual(info.root, "");
            out = evalc("txt = agentSetup.internal.polyspace.report(info, true);");
            testCase.verifyTrue(startsWith(txt, "WARN"));
            testCase.verifySubstring(out, "will not work until");
        end

        function foundOnThePath(testCase)
            root = testCase.install("here", "R2026a", ["polyspace-code-prover", "polyspace-test"]);
            setenv("PATH", strjoin([testCase.Dir, fullfile(root, "polyspace", "bin")], pathsep));
            info = agentSetup.internal.polyspace.findInstall(strings(1, 0));
            testCase.verifyEqual(info.root, root);
            testCase.verifyEqual(info.release, "R2026a");
            testCase.verifyTrue(info.visible);
            testCase.verifyEqual(info.groups, ["polyspace-code-prover", "polyspace-test"]);
            evalc("txt = agentSetup.internal.polyspace.report(info, true);");
            testCase.verifyEqual(txt, "found at " + root);
        end

        function variableComesFirst(testCase)
            onPath = testCase.install("one", "R2025b", "polyspace-bug-finder");
            byVariable = testCase.install("two", "R2026a", "polyspace-bug-finder-server");
            setenv("PATH", fullfile(onPath, "polyspace", "bin"));
            setenv("MW_MCP_SERVER_POLYSPACE_ROOT", byVariable);
            testCase.verifyEqual(agentSetup.internal.polyspace.findInstall(strings(1, 0)).root, byVariable);
        end

        function newestInstallFolderIsNotOnThePath(testCase)
            testCase.install(fullfile("Polyspace", "R2025a"), "R2025a", "polyspace-bug-finder");
            newest = testCase.install(fullfile("Polyspace", "R2026a"), "R2026a", "polyspace-bug-finder");
            info = agentSetup.internal.polyspace.findInstall(testCase.Dir);
            testCase.verifyEqual(info.root, newest);
            testCase.verifyFalse(info.visible);
            out = evalc("txt = agentSetup.internal.polyspace.report(info, true);");
            testCase.verifyTrue(startsWith(txt, "WARN"));
            testCase.verifySubstring(out, "MW_MCP_SERVER_POLYSPACE_ROOT");
            evalc("txt = agentSetup.internal.polyspace.report(info, false);");
            testCase.verifyEqual(txt, "found at " + newest, "The entries made here name the folder.");
        end

        function oldReleaseWarns(testCase)
            testCase.install("Polyspace", "R2024b", "polyspace-bug-finder");
            info = agentSetup.internal.polyspace.findInstall(testCase.Dir); %#ok<NASGU> used in evalc
            evalc("txt = agentSetup.internal.polyspace.report(info, true);");
            testCase.verifySubstring(txt, "too old");
        end
    end
end
