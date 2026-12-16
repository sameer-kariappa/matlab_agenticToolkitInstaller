classdef SkillsTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.skills.syncMarkedCopies and markedFolders: the
    % skill copies made for Cursor and Grok Build, in temporary folders.

    properties
        Root string          % fake toolkits root
        Target string        % an agent's skills folder
        Wanted string
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function makeToolkits(testCase)
            tmp = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            testCase.Root = fullfile(tmp, "toolkits");
            testCase.Target = fullfile(tmp, "agent", "skills");
            testCase.Wanted = ["MATK", "matlab-core", "matlab-a"; "SATK", "simulink-core", "simulink-b"];
            for k = 1:size(testCase.Wanted, 1)
                d = fullfile(testCase.Root, agentSetup.internal.skills.kitRepo(testCase.Wanted(k, 1)), ...
                    "skills-catalog", testCase.Wanted(k, 2), testCase.Wanted(k, 3));
                mkdir(d);
                agentSetup.internal.util.writeText(fullfile(d, "SKILL.md"), "name: " + testCase.Wanted(k, 3));
            end
        end
    end

    methods
        function c = sync(testCase, wanted, replace)
            c = agentSetup.internal.skills.syncMarkedCopies(testCase.Target, wanted, testCase.Root, ...
                ".old-marker", replace, "Test agent");
        end

        function makeFolder(testCase, name, markerFile)
            d = fullfile(testCase.Target, name);
            mkdir(d);
            if markerFile ~= "", fclose(fopen(fullfile(d, markerFile), "w")); end
        end
    end

    methods (Test)
        function copiesAndMarks(testCase)
            c = testCase.sync(testCase.Wanted, false);
            testCase.verifyEqual([c.copied, c.removed, c.skipped], [2 0 0]);
            names = agentSetup.internal.skills.markedFolders(testCase.Target, agentSetup.internal.skills.marker());
            testCase.verifyEqual(sort(names), sort(testCase.Wanted(:, 3).'));
            testCase.verifyTrue(isfile(fullfile(testCase.Target, "matlab-a", "SKILL.md")));
        end

        function rerunReplacesMarkedCopies(testCase)
            testCase.sync(testCase.Wanted, false);
            c = testCase.sync(testCase.Wanted(1, :), false);      % one group dropped
            testCase.verifyEqual([c.removed, c.copied], [2 1]);
            testCase.verifyFalse(isfolder(fullfile(testCase.Target, "simulink-b")));
        end

        function oldMarkersAreRemovedToo(testCase)
            testCase.makeFolder("old-skill", ".old-marker");
            c = testCase.sync(testCase.Wanted, false);
            testCase.verifyEqual(c.removed, 1);
            testCase.verifyFalse(isfolder(fullfile(testCase.Target, "old-skill")));
        end

        function unmarkedFoldersStay(testCase)
            testCase.makeFolder("my-own-skill", "");
            testCase.makeFolder("matlab-a", "");                   % in the way of a wanted skill
            c = testCase.sync(testCase.Wanted, false);
            testCase.verifyEqual([c.copied, c.skipped, c.replaced], [1 1 0]);
            testCase.verifyTrue(isfolder(fullfile(testCase.Target, "my-own-skill")));
            testCase.verifyFalse(isfile(fullfile(testCase.Target, "matlab-a", "SKILL.md")), "Left alone.");
        end

        function replaceMovesToBackup(testCase)
            testCase.makeFolder("matlab-a", "");
            c = testCase.sync(testCase.Wanted, true);
            testCase.verifyEqual([c.copied, c.replaced], [2 1]);
            backups = dir(fullfile(fileparts(testCase.Target), "skills-backup", "*", "matlab-a"));
            testCase.verifyNotEmpty(backups, "The unmarked folder was moved, not deleted.");
        end

        function markedFoldersIgnoresFilesAndHidden(testCase)
            testCase.makeFolder(".hidden", agentSetup.internal.skills.marker());
            mkdir(testCase.Target);
            fclose(fopen(fullfile(testCase.Target, "file.txt"), "w"));
            testCase.verifyEmpty(agentSetup.internal.skills.markedFolders(testCase.Target, ".mathworks-managed"));
            testCase.verifyEmpty(agentSetup.internal.skills.markedFolders(fullfile(testCase.Target, "none"), "x"));
        end
    end
end
