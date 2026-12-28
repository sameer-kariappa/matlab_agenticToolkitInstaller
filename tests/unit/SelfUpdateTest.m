classdef SelfUpdateTest < matlab.unittest.TestCase
    % Tests for agenticMATLAB_selfUpdate and the question in agenticMATLAB_setup. Each test
    % updates a copy of these scripts in a temporary folder, from releases made in another
    % one (AGENTICMATLAB_TEST_RELEASES), so nothing is downloaded and the repository is not
    % changed. The real release files are made by .github/scripts/build_release.py.

    properties
        Home string
        App string          % the copy that is updated
        Releases string     % <version>/agenticMATLAB.zip and release.json, and latest/
    end

    methods (TestMethodSetup)
        function makeApp(testCase)
            import matlab.unittest.fixtures.*
            saved = [];
            if ispref("MatlabAgenticToolkits"), saved = getpref("MatlabAgenticToolkits"); end
            testCase.addTeardown(@SelfUpdateTest.restorePrefs, saved);
            testCase.Home = testCase.applyFixture(TemporaryFolderFixture).Folder;
            testCase.Releases = fullfile(testCase.Home, "releases");
            testCase.App = fullfile(testCase.Home, "my scripts");    % with a space
            repo = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            mkdir(testCase.App);
            copyfile(fullfile(repo, "agenticMATLAB_*.m"), testCase.App);
            copyfile(fullfile(repo, "+agentSetup"), fullfile(testCase.App, "+agentSetup"));
            SelfUpdateTest.put(fullfile(testCase.App, "docs", "old.md"), "only in the old version");
            SelfUpdateTest.put(fullfile(testCase.App, "docs", "kept.md"), "v1");
            SelfUpdateTest.writeManifest(testCase.App, "v0.5.0");
            testCase.applyFixture(PathFixture(testCase.App));
            testCase.applyFixture(EnvironmentVariableFixture(SelfUpdateTest.homeName(), testCase.Home));
            testCase.applyFixture(EnvironmentVariableFixture("AGENTICMATLAB_TEST_RELEASES", testCase.Releases));
            testCase.addTeardown(@() agentSetup.internal.util.autoAnswers("set", strings(1, 0)));
        end
    end

    methods (Static)
        function name = homeName()
            name = "HOME";
            if ispc, name = "USERPROFILE"; end
        end

        function restorePrefs(saved)
            if ispref("MatlabAgenticToolkits"), rmpref("MatlabAgenticToolkits"); end
            if isstruct(saved), setpref("MatlabAgenticToolkits", fieldnames(saved), struct2cell(saved)); end
        end

        function put(file, txt)
            if ~isfolder(fileparts(file)), mkdir(fileparts(file)); end
            fid = fopen(file, "w");
            fprintf(fid, "%s", txt);
            fclose(fid);
        end

        function writeManifest(root, version, extra)
            % +agentSetup/release.json, as build_release.py makes it. extra: more paths to list.
            arguments
                root (1,1) string
                version (1,1) string
                extra (1,:) string = strings(1, 0)
            end
            file = fullfile(root, "+agentSetup", "release.json");
            if isfile(file), delete(file); end
            d = dir(fullfile(root, "**", "*"));
            d = d(~[d.isdir] & ~startsWith(string({d.name}), "."));
            files = string(fullfile({d.folder}, {d.name}));
            sums = [agentSetup.internal.selfupdate.sha256(files), repmat("0", size(extra))];
            paths = [replace(extractAfter(files, strlength(root) + 1), "\", "/"), extra];
            SelfUpdateTest.put(file, jsonencode(struct("version", version, "commit", "abc123", ...
                "files", struct("path", cellstr(paths), "sha256", cellstr(sums)))));
        end

        function out = code(file)
            out = string(fileread(file));
        end
    end

    methods
        function release(testCase, version, opts)
            % Make a release: the copy's files with docs/old.md dropped, docs/kept.md
            % changed, a new helper, and a setup that says which version it is.
            arguments
                testCase
                version (1,1) string
                opts.MinimumMatlab (1,1) string = "R2023a"
                opts.Sha256 (1,1) string = ""
                opts.Extra (1,:) string = strings(1, 0)
            end
            stage = string(tempname(testCase.Home));
            copyfile(testCase.App, stage);
            delete(fullfile(stage, "docs", "old.md"));
            SelfUpdateTest.put(fullfile(stage, "docs", "kept.md"), "v2");
            SelfUpdateTest.put(fullfile(stage, "+agentSetup", "+internal", "+new", "helper.m"), ...
                "function v = helper()" + newline + "v = ""new helper"";" + newline + "end" + newline);
            SelfUpdateTest.put(fullfile(stage, "agenticMATLAB_setup.m"), ...
                "function v = agenticMATLAB_setup(varargin)" + newline + ...
                "v = ""new setup, "" + agentSetup.internal.new.helper();" + newline + "end" + newline);
            SelfUpdateTest.writeManifest(stage, version, opts.Extra);
            for name = [version, "latest"]
                folder = fullfile(testCase.Releases, name);
                if ~isfolder(folder), mkdir(folder); end
            end
            zipFile = fullfile(testCase.Releases, version, "agenticMATLAB.zip");
            zip(zipFile, "*", stage);
            sum = opts.Sha256;
            if sum == "", sum = agentSetup.internal.selfupdate.sha256(zipFile); end
            SelfUpdateTest.put(fullfile(testCase.Releases, "latest", "release.json"), jsonencode(struct( ...
                "version", version, "commit", "def456", "minimumMatlab", opts.MinimumMatlab, "sha256", sum)));
        end

        function [result, out] = update(~, varargin)
            result = [];
            out = string(evalc("result = agenticMATLAB_selfUpdate(varargin{:});"));
        end

        function verifyUnchanged(testCase, before)
            testCase.verifyEqual(testCase.contents(), before, "Nothing in the folder changed.");
        end

        function all = contents(testCase)
            % Every file of the copy, with its checksum.
            d = dir(fullfile(testCase.App, "**", "*"));
            files = sort(string(fullfile({d(~[d.isdir]).folder}, {d(~[d.isdir]).name})));
            all = [files; agentSetup.internal.selfupdate.sha256(files)];
        end

        function f = archive(testCase, varargin)
            f = fullfile(testCase.Home, ".matlab-agentic-setup", "archive", varargin{:});
        end
    end

    methods (Test)
        function versionOrder(testCase)
            import agentSetup.internal.*
            newer = ["v0.5.0.1" "v0.5.0"; "v0.5.1" "v0.5.0.9"; "v0.10.0" "v0.9.0"; "v0.5.0.10" "v0.5.0.9"; ...
                "v1.0.0" "v0.99.99"; "v0.4.1" ""];
            for k = 1:height(newer)
                testCase.verifyTrue(selfupdate.isNewer(newer(k, 1), newer(k, 2)), strjoin(newer(k, :), " > "));
                testCase.verifyFalse(selfupdate.isNewer(newer(k, 2), newer(k, 1)), strjoin(newer(k, :), " > "));
            end
            testCase.verifyFalse(selfupdate.isNewer("v0.5.0", "v0.5.0"));
            testCase.verifyFalse(selfupdate.isNewer("v0.5.0.0", "v0.5.0"));
        end

        function checksum(testCase)
            file = fullfile(testCase.Home, "it's a file.txt");
            SelfUpdateTest.put(file, "abc");
            testCase.verifyEqual(agentSetup.internal.selfupdate.sha256([file, "missing"]), ...
                ["ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", ""]);
        end

        function updateReplacesTheVersion(testCase)
            before = SelfUpdateTest.code(fullfile(testCase.App, "agenticMATLAB_setup.m"));
            testCase.release("v0.5.0.1");
            SelfUpdateTest.put(fullfile(testCase.App, "my notes.txt"), "mine");
            SelfUpdateTest.put(fullfile(testCase.App, "docs", "mine.md"), "mine");
            [r, out] = testCase.update();
            testCase.verifyEqual([r.status, r.installed, r.latest], ["updated", "v0.5.0", "v0.5.0.1"], out);
            testCase.verifySubstring(out, "Now run agenticMATLAB_setup again.");
            testCase.verifyEqual(SelfUpdateTest.code(fullfile(testCase.App, "docs", "kept.md")), "v2");
            testCase.verifyFalse(isfile(fullfile(testCase.App, "docs", "old.md")), "Not in the new version.");
            testCase.verifyTrue(isfile(fullfile(testCase.App, "my notes.txt")), "Your own files stay.");
            testCase.verifyTrue(isfile(fullfile(testCase.App, "docs", "mine.md")), "Your own files stay.");
            testCase.verifyEqual(r.archive, testCase.archive("scripts-v0.5.0"));
            testCase.verifyEqual(SelfUpdateTest.code(fullfile(r.archive, "agenticMATLAB_setup.m")), before);
            testCase.verifyTrue(isfile(fullfile(r.archive, "docs", "old.md")));
            testCase.verifyFalse(isfile(fullfile(r.archive, "my notes.txt")));
            testCase.verifyEqual(agentSetup.internal.selfupdate.installedVersion(testCase.App).version, "v0.5.0.1");
            testCase.verifyEqual(agenticMATLAB_setup(), "new setup, new helper", "The next call is all new.");
            r = testCase.update();
            testCase.verifyEqual(r.status, "up to date");
        end

        function yourFunctionsKeepTheirState(testCase)
            SelfUpdateTest.put(fullfile(testCase.Home, "path", "countCalls.m"), join(["function n = countCalls()", ...
                "persistent k", "if isempty(k), k = 0; end", "k = k + 1; n = k;", "end"], newline));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(fullfile(testCase.Home, "path")));
            countCalls();
            testCase.release("v0.5.1");
            testCase.update();
            testCase.verifyEqual(countCalls(), 2);
        end

        function emptyFoldersGo(testCase)
            SelfUpdateTest.put(fullfile(testCase.App, "+agentSetup", "+internal", "+gone", "f.m"), "function f(), end");
            SelfUpdateTest.writeManifest(testCase.App, "v0.5.0");
            testCase.release("v0.5.1");
            % Take +gone out of the release, and list its files again without it.
            stage = string(tempname(testCase.Home));
            zipFile = fullfile(testCase.Releases, "v0.5.1", "agenticMATLAB.zip");
            unzip(zipFile, stage);
            rmdir(fullfile(stage, "+agentSetup", "+internal", "+gone"), "s");
            SelfUpdateTest.writeManifest(stage, "v0.5.1");
            zip(zipFile, "*", stage);
            file = fullfile(testCase.Releases, "latest", "release.json");
            info = jsondecode(fileread(file));
            info.sha256 = agentSetup.internal.selfupdate.sha256(zipFile);
            SelfUpdateTest.put(file, jsonencode(info));
            testCase.update();
            testCase.verifyFalse(isfolder(fullfile(testCase.App, "+agentSetup", "+internal", "+gone")));
            testCase.verifyTrue(isfolder(fullfile(testCase.App, "docs")));
        end

        function checkOnly(testCase)
            testCase.release("v0.5.1");
            before = testCase.contents();
            r = testCase.update("CheckOnly", true);
            testCase.verifyEqual(r.status, "available");
            testCase.verifyUnchanged(before);
        end

        function olderReleaseIsNotOffered(testCase)
            testCase.release("v0.4.9");
            r = testCase.update();
            testCase.verifyEqual(r.status, "up to date");
        end

        function changedFileIsAskedAbout(testCase)
            mine = fullfile(testCase.App, "agenticMATLAB_registerSkills.m");
            testCase.release("v0.5.1");
            SelfUpdateTest.put(mine, "% my change");
            before = testCase.contents();
            agentSetup.internal.util.autoAnswers("set", "Cancel");
            [r, out] = testCase.update();
            testCase.verifyEqual(r.status, "cancelled");
            testCase.verifySubstring(out, "agenticMATLAB_registerSkills.m");
            testCase.verifyUnchanged(before);
            agentSetup.internal.util.autoAnswers("set", "Replace");
            r = testCase.update();
            testCase.verifyEqual(r.status, "updated");
            testCase.verifyEqual(SelfUpdateTest.code(fullfile(r.archive, "agenticMATLAB_registerSkills.m")), "% my change");
            testCase.verifyNotEqual(SelfUpdateTest.code(mine), "% my change");
        end

        function changedFileWithNobodyToAsk(testCase)
            testCase.assumeFalse(agentSetup.internal.selfupdate.canAsk(), "Someone can answer: only with matlab -batch.");
            testCase.release("v0.5.1");
            SelfUpdateTest.put(fullfile(testCase.App, "docs", "kept.md"), "my change");
            before = testCase.contents();
            testCase.verifyError(@() testCase.update(), "agenticMATLAB_selfUpdate:changedFiles");
            testCase.verifyUnchanged(before);
        end

        function damagedDownloadChangesNothing(testCase)
            before = testCase.contents();
            testCase.release("v0.5.1", Sha256="0000");
            testCase.verifyError(@() testCase.update(), "agenticMATLAB_selfUpdate:badDownload");
            testCase.release("v0.5.1", Extra="docs/missing.md");
            testCase.verifyError(@() testCase.update(), "agenticMATLAB_selfUpdate:badRelease");
            testCase.release("v0.5.1", Extra="docs/../../outside.md");
            testCase.verifyError(@() testCase.update(), "agenticMATLAB_selfUpdate:badRelease");
            testCase.verifyUnchanged(before);
            testCase.verifyFalse(isfolder(testCase.archive()));
        end

        function failedReplaceIsUndone(testCase)
            testCase.release("v0.5.1");
            locked = fullfile(testCase.App, "docs", "kept.md");
            java.io.File(locked).setReadOnly();
            testCase.addTeardown(@() java.io.File(locked).setWritable(true));
            [fid, ~] = fopen(locked, "a");
            if fid > 0, fclose(fid); end
            testCase.assumeLessThan(fid, 0, "This account can write read-only files.");
            before = testCase.contents();
            testCase.verifyError(@() testCase.update(), "agenticMATLAB_selfUpdate:replaceFailed");
            testCase.verifyUnchanged(before);
        end

        function newerMatlabNeeded(testCase)
            testCase.release("v0.5.1", MinimumMatlab="R2099a");
            before = testCase.contents();
            testCase.verifyError(@() testCase.update(), "agenticMATLAB_selfUpdate:oldRelease");
            testCase.verifyUnchanged(before);
        end

        function cloneIsLeftAlone(testCase)
            testCase.release("v0.5.1");
            mkdir(fullfile(testCase.App, ".git"));
            before = testCase.contents();
            [r, out] = testCase.update();
            testCase.verifyEqual(r.status, "clone");
            testCase.verifySubstring(out, "git pull");
            testCase.verifyUnchanged(before);
            testCase.verifySubstring(evalc("updated = agentSetup.internal.selfupdate.offer();"), "development copy");
            testCase.verifyFalse(updated);
        end

        function sourceCodeDownloadIsUpdated(testCase)
            testCase.release("v0.5.1");
            delete(fullfile(testCase.App, "+agentSetup", "release.json"));
            r = testCase.update();
            testCase.verifyEqual(r.status, "updated");
            testCase.verifyTrue(isfile(fullfile(testCase.App, "docs", "old.md")), "It is not known whose file this is.");
            testCase.verifyEqual(agentSetup.internal.selfupdate.installedVersion(testCase.App).version, "v0.5.1");
            testCase.verifyTrue(isfile(fullfile(r.archive, "agenticMATLAB_setup.m")));
        end

        function setupUpdatesAndStops(testCase)
            testCase.release("v0.5.1");
            agentSetup.internal.util.autoAnswers("set", "Update");
            info = [];
            out = evalc("info = agenticMATLAB_setup();");
            testCase.verifySubstring(out, "Setup scripts updated to v0.5.1.");
            testCase.verifyEqual(info, struct(), out);
            testCase.verifyFalse(isfolder(fullfile(testCase.Home, ".matlab-agentic-setup", "logs")), "Setup did not start.");
            clear agenticMATLAB_setup      % MATLAB does this itself at the next prompt
            testCase.verifyEqual(agenticMATLAB_setup(), "new setup, new helper");
        end

        function setupGoesOnWithoutTheUpdate(testCase)
            testCase.release("v0.5.1");
            before = testCase.contents();
            agentSetup.internal.util.autoAnswers("set", ["Not now", ""]);    % then closes the toolkits window
            out = evalc("agenticMATLAB_setup();");
            testCase.verifySubstring(out, "v0.5.0 -> v0.5.1");
            testCase.verifySubstring(out, "Cancelled: nothing was changed.");
            agentSetup.internal.util.autoAnswers("set", "");
            out = evalc("agenticMATLAB_setup(CheckForUpdate=false);");
            testCase.verifyFalse(contains(out, "v0.5.1"));
            testCase.verifyUnchanged(before);
            d = dir(fullfile(testCase.Home, ".matlab-agentic-setup", "logs", "*.log"));
            testCase.verifySubstring(fileread(fullfile(d(1).folder, d(1).name)), "Scripts: v0.5.0 abc123");
        end

        function setupGoesOnWhenTheUpdateFails(testCase)
            testCase.release("v0.5.1", Sha256="0000");
            agentSetup.internal.util.autoAnswers("set", ["Update", ""]);
            out = evalc("agenticMATLAB_setup();");
            testCase.verifySubstring(out, "The scripts were not updated");
            testCase.verifySubstring(out, "Cancelled: nothing was changed.");
        end

        function setupGoesOnOffline(testCase)
            agentSetup.internal.util.autoAnswers("set", "");
            out = evalc("agenticMATLAB_setup();");         % no release was published
            testCase.verifySubstring(out, "Could not check for a newer version");
            testCase.verifySubstring(out, "Cancelled: nothing was changed.");
        end

        function nobodyToAskOnlyTells(testCase)
            testCase.assumeFalse(agentSetup.internal.selfupdate.canAsk(), "Someone can answer: only with matlab -batch.");
            testCase.release("v0.5.1");
            out = evalc("updated = agentSetup.internal.selfupdate.offer();");
            testCase.verifyFalse(updated);
            testCase.verifySubstring(out, "agenticMATLAB_selfUpdate");
        end
    end
end
