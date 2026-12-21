classdef SetupFlowTest < matlab.unittest.TestCase
    % The whole of setupMatlabAgents and registerMatlabSkills, run against a fake
    % Agentic Toolkit Installer (a shell script) and fake toolkits in a temporary
    % home folder. Nothing outside temporary folders changes: the
    % MatlabAgenticToolkits preferences are restored afterwards, and the questions
    % are answered through agentSetup.internal.util.autoAnswers.
    %
    % Needs macOS or Linux (the fake installer is a shell script). Skipped when an
    % old add-on or setupAgenticToolkit is installed, because step 1 would remove it.
    % Step 1 asks GitHub for the latest releases; without internet it only warns.

    properties
        Home string
        Storage string
        Installer string
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end

        function checkComputer(testCase)
            testCase.assumeFalse(ispc, "The fake installer these tests use is a shell script, so they run on macOS and Linux, not Windows.");
            testCase.assumeEqual(exist("setupAgenticToolkit", "file"), 0, ...
                "setupAgenticToolkit is on the path: step 1 would run its uninstall.");
            names = strings(0, 1);
            try
                names = string(matlab.addons.installedAddons().Name);
            catch
            end
            testCase.assumeFalse(any(ismember(["MathWorks Agentic Toolkit Setup", "MATLAB MCP Core Server Toolbox"], names)), ...
                "An old add-on is installed: step 1 would uninstall it.");
        end
    end

    methods (TestMethodSetup)
        function keepPreferences(testCase)
            for group = ["MatlabAgenticToolkits", "ClaudeAgenticToolkits"]
                saved = [];
                if ispref(group), saved = getpref(group); end
                testCase.addTeardown(@SetupFlowTest.restorePrefs, group, saved);
            end
            if ispref("MatlabAgenticToolkits", "IncludePolyspace")      % start without Polyspace
                rmpref("MatlabAgenticToolkits", "IncludePolyspace");
            end
            testCase.addTeardown(@() agentSetup.internal.util.autoAnswers("set", strings(1, 0)));
        end

        function makeFakeHome(testCase)
            import matlab.unittest.fixtures.*
            testCase.Home = testCase.applyFixture(TemporaryFolderFixture).Folder;
            testCase.applyFixture(EnvironmentVariableFixture("HOME", testCase.Home));
            testCase.Storage = fullfile(testCase.Home, "storage");
            s = testCase.Storage;
            % The installed toolkits: two MATLAB skills in matlab-core, one Simulink
            % skill in the required group model-based-design-core.
            matk = fullfile(s, "toolkits", "matlab-agentic-toolkit");
            satk = fullfile(s, "toolkits", "simulink-agentic-toolkit");
            SetupFlowTest.put(fullfile(matk, "manifest.yaml"), join(["skill-groups:", "  - name: matlab-core", ...
                "    display-name: ""MATLAB Core""", "  - name: matlab-programming"], newline));
            SetupFlowTest.put(fullfile(satk, "manifest.yaml"), join(["skill-groups:", ...
                "  - name: model-based-design-core", "    required: true"], newline));
            for skill = ["matlab-core/matlab-demo-a", "matlab-core/matlab-demo-b", "matlab-programming/matlab-demo-c"]
                SetupFlowTest.put(fullfile(matk, "skills-catalog", skill, "SKILL.md"), "name: " + skill);
            end
            SetupFlowTest.put(fullfile(satk, "skills-catalog", "model-based-design-core", "simulink-demo", "SKILL.md"), "name: x");
            SetupFlowTest.put(fullfile(matk, "tools-catalog", "matlab-core", "tools.json"), "{}");
            SetupFlowTest.put(fullfile(satk, "tools", "tools.json"), "{}");
            SetupFlowTest.put(fullfile(s, "bin", "matlab-mcp-server"), "");
            SetupFlowTest.put(fullfile(s, "state.yaml"), join(["toolkits:", ...
                "    matlab-agentic-toolkit:", "        version: MATK-2026.12.a", ...
                "    simulink-agentic-toolkit:", "        version: SATK-2026.12.b", ...
                "mcp-servers:", "    matlab:", "        extensions:", ...
                "            - path: toolkits/matlab-agentic-toolkit/tools-catalog/matlab-core/tools.json", ...
                "disable-telemetry: false"], newline));
            % The fake installer: answers version, status, install and configure, and
            % writes the arguments it got to <storage>/<command>-args.txt and its PATH
            % to <storage>/<command>-path.txt.
            testCase.Installer = fullfile(testCase.Home, "bin", "agentic-toolkit-installer");
            SetupFlowTest.put(testCase.Installer, join(["#!/bin/sh", ...
                "S='" + s + "'", ...
                "echo ""$@"" > ""$S/$1-args.txt""", ...
                "echo ""$PATH"" > ""$S/$1-path.txt""", ...
                "case ""$1"" in", ...
                "  version) echo 'github.com/matlab/agentic-toolkit-installer v0.4.1' ;;", ...
                "  status) printf 'Storage: %s\n\nToolkits:\n  matlab-agentic-toolkit @ MATK-2026.12.a\n" + ...
                    "  simulink-agentic-toolkit @ SATK-2026.12.b\n  matlab-mcp-server @ v0.17.0\n\n" + ...
                    "Agents:\n  Claude Code\n    User Settings: MCP configured, 2 active skill groups\n' ""$S"" ;;", ...
                "  install) echo 'Installing toolkits for R2026b' ;;", ...
                "  configure) echo 'Configuring Claude Code ... done' ;;", ...
                "  *) exit 2 ;;", ...
                "esac"], newline) + newline);
            % Your skills list: matlab-core Yes, matlab-programming No.
            SetupFlowTest.put(fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md"), join([ ...
                "## MATLAB Agentic Toolkit (MATK)", "", "| Group | Skills | Use |", "|---|---|---|", ...
                "| matlab-core | matlab-demo-a, matlab-demo-b | Yes |", ...
                "| matlab-programming | matlab-demo-c, x | No |"], newline));
            % Grok Build is "installed" in the fake home.
            SetupFlowTest.put(fullfile(testCase.Home, ".grok", "bin", "grok"), "");
        end
    end

    methods (Static)
        function put(file, txt)
            % Write a file, making its folder first.
            if ~isfolder(fileparts(file)), mkdir(fileparts(file)); end
            agentSetup.internal.util.writeText(file, txt);
        end

        function restorePrefs(group, saved)
            if ispref(group), rmpref(group); end
            if isstruct(saved)
                f = fieldnames(saved);
                setpref(group, f, struct2cell(saved));
            end
        end
    end

    methods
        function [info, out] = runSetup(testCase, agents, answers, varargin)
            % varargin: more Name=Value options for setupMatlabAgents.
            agentSetup.internal.util.autoAnswers("set", answers);
            run = @() setupMatlabAgents(agents, "InstallerPath", testCase.Installer, ...
                "FixStartup", false, "AskRegisterSkills", false, varargin{:}); %#ok<NASGU> used in evalc
            info = [];
            out = evalc("info = run();");
        end

        function kits = configuredToolkits(testCase)
            % The toolkits named in the last call of the installer's configure.
            args = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
            kits = string(regexp(args, "(?<=--toolkit )\S+", "match"));
        end

        function root = addPolyspace(testCase)
            % The Polyspace toolkit in the storage folder, and a fake Polyspace with
            % Bug Finder only, where the MCP server looks first.
            kit = fullfile(testCase.Storage, "toolkits", "polyspace-agentic-toolkit");
            names = ["polyspace-core", "polyspace-static-core", "polyspace-bug-finder", "polyspace-code-prover"];
            lines = "skill-groups:";
            for k = 1:numel(names)
                lines = [lines, "  - name: " + names(k)]; %#ok<AGROW>
                if k <= 2, lines(end+1) = "    required: true"; end %#ok<AGROW>
                SetupFlowTest.put(fullfile(kit, "skills-catalog", names(k), "demo-" + names(k), "SKILL.md"), "name: x");
            end
            SetupFlowTest.put(fullfile(kit, "manifest.yaml"), join(lines, newline));
            root = string(fullfile(testCase.Home, "Polyspace", "R2026a"));
            SetupFlowTest.put(fullfile(root, "polyspace", "bin", "polyspace-bug-finder"), "");
            testCase.applyFixture(matlab.unittest.fixtures.EnvironmentVariableFixture( ...
                "MW_MCP_SERVER_POLYSPACE_ROOT", root));
        end

        function n = copies(testCase, folder)
            n = numel(agentSetup.internal.skills.markedFolders(fullfile(testCase.Home, folder, "skills"), ...
                agentSetup.internal.skills.marker()));
        end
    end

    methods (Test)
        function cursorAndGrokOnly(testCase)
            [info, out] = testCase.runSetup("GrokBuild", "Install/Update");
            testCase.verifyEqual(info.mode, "Cursor");
            testCase.verifyTrue(isfile(fullfile(testCase.Storage, "install-args.txt")), "install ran");
            args = fileread(fullfile(testCase.Storage, "install-args.txt"));
            testCase.verifySubstring(args, "--skip-configure");
            testCase.verifySubstring(out, "Running: agentic-toolkit-installer install --non-interactive --skip-configure", ...
                "Step 4 shows the command it runs.");
            testCase.verifyFalse(isfile(fullfile(testCase.Storage, "configure-args.txt")), ...
                "Cursor and Grok Build only: the installer's configure is not run.");
            testCase.verifyEqual(string(getpref("MatlabAgenticToolkits", "ToolkitsFolder")), ...
                string(fullfile(testCase.Storage, "toolkits")));
            testCase.verifyEqual(string(getpref("MatlabAgenticToolkits", "Agents")), "Cursor");

            % matlab-core (your list) plus model-based-design-core when Simulink is set up.
            expected = ["matlab-demo-a"; "matlab-demo-b"];
            if agentSetup.internal.skills.useSimulink(), expected(end+1) = "simulink-demo"; end
            testCase.verifyEqual(sort(info.skills.skills(:, 3)), sort(expected));
            testCase.verifyEqual(testCase.copies(".grok"), numel(expected));
            [ok, detail] = agentSetup.internal.toml.checkServer(fullfile(testCase.Home, ".grok", "config.toml"), ...
                "matlab", fullfile(testCase.Storage, "bin", "matlab-mcp-server"));
            testCase.verifyTrue(ok, detail);
            toml = fileread(fullfile(testCase.Home, ".grok", "config.toml"));
            testCase.verifySubstring(toml, "tools-catalog/matlab-core/tools.json", "Arguments from state.yaml.");
            if info.cursor ~= ""
                testCase.verifyEqual(testCase.copies(".cursor"), numel(expected));
            end
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
            testCase.verifySubstring(out, "Agents set up:");
        end

        function rerunChangesNothing(testCase)
            testCase.runSetup("GrokBuild", "Install/Update");
            toml = fileread(fullfile(testCase.Home, ".grok", "config.toml"));
            [info, out] = testCase.runSetup("GrokBuild", "Install/Update");
            testCase.verifyEqual(fileread(fullfile(testCase.Home, ".grok", "config.toml")), toml);
            testCase.verifySubstring(out, "already in config.toml");
            testCase.verifyEmpty(dir(fullfile(testCase.Home, ".grok", "config.toml.bak_*")), "No backup when unchanged.");
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
        end

        function allAgentsRunsConfigure(testCase)
            [info, out] = testCase.runSetup(strings(1, 0), "Install/Update");
            testCase.verifyEqual(info.mode, "all");
            args = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
            testCase.verifySubstring(args, "--skill-group matlab-core");
            testCase.verifyFalse(contains(args, "matlab-programming"), "A No group is not set up.");
            testCase.verifySubstring(args, "--toolkit matlab-agentic-toolkit --toolkit simulink-agentic-toolkit");
            testCase.verifyTrue(any(info.tests(:, 2) == "Claude Code" & info.tests(:, 1) == "PASS"), out);
            testCase.verifySubstring(out, "Agents set up: Claude Code");
            testCase.verifyFalse(contains(out, "Polyspace Agentic Toolkit"), ...
                "Without IncludePolyspace the version tables leave Polyspace out.");
        end

        function otherToolkitsAreNotSetUp(testCase)
            % The installer (v0.5.0 and later) also installs the Polyspace toolkit, and
            % configure sets up every installed toolkit unless --toolkit names some.
            SetupFlowTest.put(fullfile(testCase.Storage, "toolkits", "polyspace-agentic-toolkit", ...
                "manifest.yaml"), "skill-groups:");
            testCase.runSetup(strings(1, 0), "Install/Update");
            testCase.verifyEqual(testCase.configuredToolkits(), ...
                ["matlab-agentic-toolkit", "simulink-agentic-toolkit"]);
        end

        function missingToolkitIsNotNamed(testCase)
            % configure stops with an error for a toolkit that is not installed.
            testCase.runSetup(strings(1, 0), "Install/Update");
            rmdir(fullfile(testCase.Storage, "toolkits", "simulink-agentic-toolkit"), "s");
            evalc("agentSetup.internal.installer.configure(""matlab-core"", ""user"", """");");
            testCase.verifyEqual(testCase.configuredToolkits(), "matlab-agentic-toolkit");
        end

        function polyspaceIsIncludedOnRequest(testCase)
            root = testCase.addPolyspace();
            kits = ["matlab-agentic-toolkit", "simulink-agentic-toolkit"];
            [info, out] = testCase.runSetup(strings(1, 0), ["Install/Update", "Include Polyspace"], ...
                "IncludePolyspace", true);
            testCase.verifyEqual(testCase.configuredToolkits(), [kits, "polyspace-agentic-toolkit"]);
            % Both version tables (installed vs latest, before vs after) have a row for
            % it; a row is the name padded to its column, unlike "... Toolkit (PATK)".
            testCase.verifyNumElements(regexp(out, "\n  Polyspace Agentic Toolkit   "), 2, out);
            args = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
            testCase.verifySubstring(args, "--skill-group polyspace-bug-finder", "The product found is set to Yes.");
            testCase.verifyFalse(contains(args, "polyspace-code-prover"), "Code Prover is not installed.");
            testCase.verifyTrue(any(info.tests(:, 2) == "Polyspace" & info.tests(:, 1) == "PASS"), out);
            % Grok Build (set up here, not by the installer) gets the skills and the server.
            config = fullfile(testCase.Home, ".grok", "config.toml");
            grokSkills = fullfile(testCase.Home, ".grok", "skills", "demo-polyspace-" + ["core", "static-core", "bug-finder"]);
            testCase.verifyTrue(all(isfolder(grokSkills)), out);
            testCase.verifySubstring(fileread(config), "args = ['--polyspace-root=" + root + "']");
            testCase.verifyTrue(any(info.tests(:, 2) == "Grok Build Polyspace MCP" & info.tests(:, 1) == "PASS"), out);
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);

            % Saved: a later run keeps it without asking, and a No in the list stays No.
            list = fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md");
            txt = string(fileread(list));
            SetupFlowTest.put(list, regexprep(txt, "(\*\*polyspace-bug-finder\*\*[^\n]*)Yes", "$1No"));
            evalc("registerMatlabSkills(Scope=""user"", Choose=false);");
            testCase.verifyEqual(testCase.configuredToolkits(), [kits, "polyspace-agentic-toolkit"]);
            args = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
            testCase.verifyFalse(contains(args, "--skill-group polyspace-bug-finder"));

            % false removes it, from the list too.
            evalc("registerMatlabSkills(Scope=""user"", Choose=false, IncludePolyspace=false);");
            testCase.verifyEqual(testCase.configuredToolkits(), kits);
            args = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
            testCase.verifyFalse(contains(args, "--skill-group polyspace"));
            testCase.verifyFalse(contains(fileread(list), "(PATK)"));
            testCase.verifyFalse(any(isfolder(grokSkills)));
            testCase.verifyFalse(contains(fileread(config), "polyspace"));
            testCase.verifySubstring(fileread(config), "[mcp_servers.matlab]", "The MATLAB server stays.");
        end

        function skippedPolyspaceIsNotSetUp(testCase)
            testCase.addPolyspace();
            [~, out] = testCase.runSetup(strings(1, 0), ["Install/Update", "Skip Polyspace"], "IncludePolyspace", true);
            testCase.verifySubstring(out, "Polyspace skipped");
            testCase.verifyEqual(testCase.configuredToolkits(), ["matlab-agentic-toolkit", "simulink-agentic-toolkit"]);
            testCase.verifyFalse(agentSetup.internal.polyspace.saved());
        end

        function polyspaceWithoutTheInstallerAgents(testCase)
            testCase.addPolyspace();
            [info, out] = testCase.runSetup("Cursor", ["Install/Update", "Include Polyspace"], "IncludePolyspace", true);
            testCase.verifyFalse(isfile(fullfile(testCase.Storage, "configure-args.txt")));
            testCase.verifySubstring(fileread(fullfile(testCase.Home, ".grok", "config.toml")), "[mcp_servers.polyspace]");
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
        end

        function agentFoldersGoFirst(testCase)
            % An agent off the PATH (for example managed by a company portal): its
            % folder is searched first and is first on the PATH the installer gets.
            portal = string(fullfile(testCase.Home, "portal", "bin"));
            SetupFlowTest.put(fullfile(portal, "codex"), "#!/bin/sh" + newline);
            [~, out] = testCase.runSetup(strings(1, 0), "Install/Update", "AgentFolders", portal);
            testCase.verifySubstring(out, "Agent folders");
            testCase.verifySubstring(out, fullfile(portal, "codex"));
            for cmd = ["install", "configure"]
                p = strtrim(string(fileread(fullfile(testCase.Storage, cmd + "-path.txt"))));
                testCase.verifyTrue(startsWith(p, portal + pathsep), cmd + " PATH: " + p);
            end
            testCase.verifyEqual(string(getpref("MatlabAgenticToolkits", "AgentFolders")), portal, ...
                "Saved for later runs.");
            % registerMatlabSkills uses the saved folders.
            delete(fullfile(testCase.Storage, "configure-path.txt"));
            evalc("registerMatlabSkills(Scope=""user"", Choose=false, ShowBanner=false);");
            p = strtrim(string(fileread(fullfile(testCase.Storage, "configure-path.txt"))));
            testCase.verifyTrue(startsWith(p, portal + pathsep), "register PATH: " + p);
        end

        function cancelChangesNothing(testCase)
            [~, out] = testCase.runSetup("Cursor", "Cancel");
            testCase.verifySubstring(out, "Cancelled: nothing was changed.");
            testCase.verifyFalse(isfile(fullfile(testCase.Storage, "install-args.txt")));
            testCase.verifyFalse(isfolder(fullfile(testCase.Home, ".grok", "skills")));
        end

        function registerProjectScope(testCase)
            testCase.runSetup("GrokBuild", "Install/Update");
            project = fullfile(testCase.Home, "project");
            mkdir(project);
            r = [];
            evalc("r = registerMatlabSkills(Scope=""project"", ProjectFolder=project, Choose=false, ShowBanner=false);");
            testCase.verifyEqual(r.scope, "project");
            % A project gets the required groups only, unless it has its own extras.
            nRequired = double(agentSetup.internal.skills.useSimulink());
            testCase.verifyEqual(numel(agentSetup.internal.skills.markedFolders(fullfile(project, ".grok", "skills"), ...
                agentSetup.internal.skills.marker())), nRequired);
            testCase.verifyEqual(r.grokFolder, string(fullfile(agentSetup.internal.util.javaCanonical(project), ".grok", "skills")));
        end
    end
end
