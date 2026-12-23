classdef SetupFlowTest < matlab.unittest.TestCase
    % The whole of agenticMATLAB_setup and agenticMATLAB_registerSkills, run against a fake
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
            for name = ["IncludePolyspace", "ConfigureFailed", "Agents"]      % start without earlier choices
                if ispref("MatlabAgenticToolkits", name), rmpref("MatlabAgenticToolkits", name); end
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
                "            - path: toolkits/simulink-agentic-toolkit/tools/tools.json", ...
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
        function [info, out] = runSetup(testCase, toolkits, answers, varargin)
            % varargin: more Name=Value options for agenticMATLAB_setup.
            agentSetup.internal.util.autoAnswers("set", answers);
            run = @() agenticMATLAB_setup(toolkits, "InstallerPath", testCase.Installer, ...
                "FixStartup", false, "AskRegisterSkills", false, varargin{:}); %#ok<NASGU> used in evalc
            info = [];
            out = evalc("info = run();");
        end

        function kits = configuredToolkits(testCase)
            % The toolkits named in the last call of the installer's configure.
            args = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
            kits = string(regexp(args, "(?<=--toolkit )\S+", "match"));
        end

        function txt = configureArgs(testCase)
            txt = string(fileread(fullfile(testCase.Storage, "configure-args.txt")));
        end

        function txt = grokConfig(testCase)
            txt = string(fileread(fullfile(testCase.Home, ".grok", "config.toml")));
        end

        function txt = list(testCase)
            txt = string(fileread(fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md")));
        end

        function installerSaved(testCase, toolkits, matkGroups)
            % What the MathWorks installer saves when someone runs its configure: its
            % record in state.yaml. Claude Code is "installed" (its command).
            SetupFlowTest.put(fullfile(testCase.Home, ".local", "bin", "claude"), "");
            file = fullfile(testCase.Storage, "state.yaml");
            txt = extractBefore(string(fileread(file)) + "agentic-registrations:", "agentic-registrations:");
            pad = string(repmat(' ', 1, 16));
            SetupFlowTest.put(file, join([strtrim(txt), "agentic-registrations:", "    agent-skills:", "        user:", ...
                "            toolkits:", pad + "- " + toolkits, "            skill-groups:", ...
                pad + "matlab-agentic-toolkit:", pad + "    - " + matkGroups], newline));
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
            [info, out] = testCase.runSetup(["matk", "satk"], "Install/Update", "Agents", "GrokBuild");
            testCase.verifyEqual(info.mode, "Cursor");
            testCase.verifyEqual(info.toolkits, ["matk", "satk"]);
            testCase.verifyTrue(isfile(fullfile(testCase.Storage, "install-args.txt")), "install ran");
            testCase.verifySubstring(out, "Running: agentic-toolkit-installer install --non-interactive --skip-configure", ...
                "Step 4 shows the command it runs.");
            testCase.verifyFalse(isfile(fullfile(testCase.Storage, "configure-args.txt")), ...
                "Cursor and Grok Build only: the installer's configure is not run.");
            testCase.verifyEqual(string(getpref("MatlabAgenticToolkits", "ToolkitsFolder")), ...
                string(fullfile(testCase.Storage, "toolkits")));
            testCase.verifyEqual(string(getpref("MatlabAgenticToolkits", "Agents")), "Cursor");

            % matlab-core (the saved choice) plus the required model-based-design-core.
            expected = ["matlab-demo-a"; "matlab-demo-b"; "simulink-demo"];
            testCase.verifyEqual(sort(info.skills.skills(:, 3)), sort(expected));
            testCase.verifyEqual(testCase.copies(".grok"), numel(expected));
            [ok, detail] = agentSetup.internal.toml.checkServer(fullfile(testCase.Home, ".grok", "config.toml"), ...
                "matlab", fullfile(testCase.Storage, "bin", "matlab-mcp-server"));
            testCase.verifyTrue(ok, detail);
            testCase.verifySubstring(testCase.grokConfig(), "tools-catalog/matlab-core/tools.json", "Arguments from state.yaml.");
            testCase.verifySubstring(testCase.grokConfig(), "simulink-agentic-toolkit/tools/tools.json");
            if info.cursor ~= ""
                testCase.verifyEqual(testCase.copies(".cursor"), numel(expected));
            end
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
            testCase.verifyEqual(info.agents(info.agents(:, 1) == "Grok Build", 2:3), ["Set up", "matlab MCP server, 3 skills"]);
            testCase.verifyTrue(all(info.agents(1:4, 2) == "Left out"));
        end

        function rerunChangesNothing(testCase)
            testCase.runSetup("matk", "Install/Update", "Agents", "GrokBuild");
            toml = testCase.grokConfig();
            [info, out] = testCase.runSetup("matk", "Install/Update", "Agents", "GrokBuild");
            testCase.verifyEqual(testCase.grokConfig(), toml);
            testCase.verifySubstring(out, "already in config.toml");
            testCase.verifyEmpty(dir(fullfile(testCase.Home, ".grok", "config.toml.bak_*")), "No backup when unchanged.");
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
        end

        function allAgentsRunsConfigure(testCase)
            [info, out] = testCase.runSetup(["matk", "satk"], "Install/Update");
            testCase.verifyEqual(info.mode, "all");
            testCase.verifySubstring(testCase.configureArgs(), "--skill-group matlab-core");
            testCase.verifyFalse(contains(testCase.configureArgs(), "matlab-programming"), "A No group is not set up.");
            testCase.verifySubstring(testCase.configureArgs(), "--toolkit matlab-agentic-toolkit --toolkit simulink-agentic-toolkit");
            testCase.verifyTrue(any(info.tests(:, 2) == "Claude Code" & info.tests(:, 1) == "PASS"), out);
            testCase.verifyEqual(info.agents(info.agents(:, 1) == "Claude Code", 2:3), ["Set up", "MCP configured, 2 active skill groups"]);
            testCase.verifySize(info.agents, [7 3], "Every agent has a row.");
            testCase.verifyFalse(contains(out, "Polyspace"), "Polyspace is not mentioned unless it is chosen.");
        end

        function matlabOnly(testCase)
            [info, out] = testCase.runSetup("matk", "Install/Update");
            testCase.verifyEqual(testCase.configuredToolkits(), "matlab-agentic-toolkit");
            testCase.verifyFalse(contains(testCase.configureArgs(), "model-based-design-core"));
            testCase.verifySubstring(testCase.grokConfig(), "tools-catalog/matlab-core/tools.json");
            testCase.verifyFalse(contains(testCase.grokConfig(), "simulink-agentic-toolkit"));
            testCase.verifyEqual(sort(info.skills.skills(:, 3)), ["matlab-demo-a"; "matlab-demo-b"]);
            testCase.verifySubstring(testCase.list(), "**Toolkits:** MATLAB (MATK)" + newline);
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
        end

        function matlabWithoutSkillGroups(testCase)
            % configure still runs: the agents get the MCP server.
            testCase.runSetup("matk", "Install/Update");
            evalc("agenticMATLAB_registerSkills(Scope=""user"", SkillGroups=[]);");
            testCase.verifyEqual(testCase.configuredToolkits(), "matlab-agentic-toolkit");
            testCase.verifyFalse(contains(testCase.configureArgs(), "--skill-group"));
            testCase.verifyEqual(testCase.copies(".grok"), 0);
            [info, out] = testCase.runSetup("matk", "Install/Update");
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
        end

        function simulinkOnly(testCase)
            [info, out] = testCase.runSetup("satk", "Install/Update");
            testCase.verifyEqual(testCase.configuredToolkits(), "simulink-agentic-toolkit");
            testCase.verifyEqual(info.skills.skills(:, 3), "simulink-demo");
            testCase.verifyFalse(contains(testCase.grokConfig(), "matlab-core/tools.json"));
            testCase.verifySubstring(testCase.grokConfig(), "simulink-agentic-toolkit/tools/tools.json");
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
        end

        function polyspaceOnlyReplacesTheMatlabServer(testCase)
            root = testCase.addPolyspace();
            testCase.runSetup("matk", "Install/Update");
            testCase.verifySubstring(testCase.grokConfig(), "[mcp_servers.matlab]");
            [info, out] = testCase.runSetup("patk", "Install/Update");
            testCase.verifyEqual(testCase.configuredToolkits(), "polyspace-agentic-toolkit");
            testCase.verifyFalse(contains(testCase.grokConfig(), "[mcp_servers.matlab]"), "Only what Polyspace needs.");
            testCase.verifySubstring(testCase.grokConfig(), "[mcp_servers.polyspace]");
            testCase.verifySubstring(testCase.grokConfig(), "--polyspace-root=" + root);
            testCase.verifyTrue(all(startsWith(info.skills.skills(:, 1), "PATK")));
            testCase.verifyFalse(any(contains(info.tests(:, 2), ["MATLAB", "shareMATLABSession"])));
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);
            % The MATLAB groups come back when the toolkit does.
            testCase.runSetup("matk", "Install/Update");
            testCase.verifySubstring(testCase.configureArgs(), "--skill-group matlab-core");
            testCase.verifyFalse(contains(testCase.grokConfig(), "polyspace"));
        end

        function aServerOfYourOwnStays(testCase)
            % A "matlab" entry that starts something else is not removed.
            testCase.addPolyspace();
            SetupFlowTest.put(fullfile(testCase.Home, ".grok", "config.toml"), ...
                "[mcp_servers.matlab]" + newline + "command = '/my/own/server'" + newline);
            testCase.runSetup("patk", "Install/Update");
            testCase.verifySubstring(testCase.grokConfig(), "/my/own/server");
        end

        function allThree(testCase)
            root = testCase.addPolyspace();
            [info, out] = testCase.runSetup("all", "Install/Update");
            testCase.verifyEqual(testCase.configuredToolkits(), ...
                ["matlab-agentic-toolkit", "simulink-agentic-toolkit", "polyspace-agentic-toolkit"]);
            % Both version tables (installed vs latest, before vs after) have a row for
            % it; a row is the name padded to its column.
            testCase.verifyNumElements(regexp(out, "\n  Polyspace Agentic Toolkit   "), 2, out);
            testCase.verifySubstring(testCase.configureArgs(), "--skill-group polyspace-bug-finder", "The product found is set to Yes.");
            testCase.verifyFalse(contains(testCase.configureArgs(), "polyspace-code-prover"), "Code Prover is not installed.");
            testCase.verifyTrue(any(info.tests(:, 2) == "Polyspace" & info.tests(:, 1) == "PASS"), out);
            grokSkills = fullfile(testCase.Home, ".grok", "skills", "demo-polyspace-" + ["core", "static-core", "bug-finder"]);
            testCase.verifyTrue(all(isfolder(grokSkills)), out);
            testCase.verifySubstring(testCase.grokConfig(), "args = ['--polyspace-root=" + root + "']");
            testCase.verifyTrue(any(info.tests(:, 2) == "Grok Build Polyspace MCP" & info.tests(:, 1) == "PASS"), out);
            testCase.verifyEmpty(info.tests(info.tests(:, 1) == "FAIL", :), out);

            % Remembered by the next run, and a product group turned off stays off.
            evalc("agenticMATLAB_registerSkills(Scope=""user"", SkillGroups=""matlab-core"");");
            evalc("agenticMATLAB_registerSkills(Scope=""user"", Choose=false);");
            testCase.verifyNumElements(testCase.configuredToolkits(), 3);
            testCase.verifyFalse(contains(testCase.configureArgs(), "polyspace-bug-finder"));

            % Toolkits changes them: Polyspace's skills and server go, MATLAB's stay.
            evalc("agenticMATLAB_registerSkills(Scope=""user"", Choose=false, Toolkits=[""matk"",""satk""]);");
            testCase.verifyEqual(testCase.configuredToolkits(), ["matlab-agentic-toolkit", "simulink-agentic-toolkit"]);
            testCase.verifyFalse(contains(testCase.configureArgs(), "--skill-group polyspace"));
            testCase.verifyFalse(any(isfolder(grokSkills)));
            testCase.verifyFalse(contains(testCase.grokConfig(), "polyspace"));
            testCase.verifySubstring(testCase.grokConfig(), "[mcp_servers.matlab]");
        end

        function windowChoosesTheToolkits(testCase)
            [info, ~] = testCase.runSetup(strings(1, 0), ["satk", "Install/Update"]);
            testCase.verifyEqual(info.toolkits, "satk");
        end

        function cancelInTheWindowChangesNothing(testCase)
            [~, out] = testCase.runSetup(strings(1, 0), "");
            testCase.verifySubstring(out, "Cancelled: nothing was changed.");
            testCase.verifyFalse(isfile(fullfile(testCase.Storage, "install-args.txt")));
        end

        function withoutDesktopToolkitsAreNeeded(testCase)
            testCase.assumeFalse(usejava("desktop"), "The MATLAB desktop is running, so a window asks instead.");
            testCase.verifyError(@() testCase.runSetup(strings(1, 0), strings(1, 0)), "agenticMATLAB_setup:noToolkits");
        end

        function installerChoicesComeFirst(testCase)
            % Someone ran the MathWorks installer and chose other groups and toolkits.
            testCase.runSetup(["matk", "satk"], "Install/Update");
            testCase.installerSaved("matlab-agentic-toolkit", "matlab-programming");
            before = fileread(fullfile(testCase.Storage, "state.yaml"));
            testCase.verifyEqual(agentSetup.internal.toolkit.remembered(), "matk");
            out = evalc("agenticMATLAB_registerSkills(Scope=""user"", Choose=false);");
            testCase.verifySubstring(out, "MATK on: matlab-programming; off: matlab-core.");
            testCase.verifyEqual(testCase.configuredToolkits(), "matlab-agentic-toolkit");
            testCase.verifySubstring(testCase.configureArgs(), "--skill-group matlab-programming");
            testCase.verifyFalse(contains(testCase.configureArgs(), "matlab-core"));
            testCase.verifyEqual(testCase.copies(".grok"), 1, "The other agents follow.");
            testCase.verifyFalse(contains(testCase.grokConfig(), "simulink-agentic-toolkit"), "The server follows too.");
            testCase.verifyEqual(fileread(fullfile(testCase.Storage, "state.yaml")), before, "Never written here.");
            out = evalc("agenticMATLAB_registerSkills(Scope=""user"", Choose=false);");
            testCase.verifyFalse(contains(out, "Changed with the MathWorks installer"), "Said once.");
        end

        function listIsUsedWithoutTheInstallerAgents(testCase)
            testCase.installerSaved("matlab-agentic-toolkit", "matlab-programming");
            testCase.runSetup(["matk", "satk"], "Install/Update", "Agents", "Cursor");
            [keys, source] = agentSetup.internal.toolkit.remembered();
            testCase.verifyEqual(keys, ["matk", "satk"]);
            testCase.verifyEqual(source, "list");
            testCase.verifyTrue(isfolder(fullfile(testCase.Home, ".grok", "skills", "matlab-demo-a")));
            testCase.verifyFalse(isfolder(fullfile(testCase.Home, ".grok", "skills", "matlab-demo-c")));
        end

        function failedConfigureKeepsYourChoice(testCase)
            % The installer saved nothing, so its older record must not win the next time.
            testCase.installerSaved("matlab-agentic-toolkit", "matlab-programming");
            SetupFlowTest.put(testCase.Installer, replace(string(fileread(testCase.Installer)), ...
                "echo 'Configuring Claude Code ... done'", "echo 'No supported agents were detected.'; exit 1"));
            testCase.runSetup("satk", "Install/Update");
            testCase.verifyEqual(agentSetup.internal.toolkit.remembered(), "satk");
        end

        function skillGroupsOption(testCase)
            testCase.runSetup(["matk", "satk"], "Install/Update");
            evalc("agenticMATLAB_registerSkills(Scope=""user"", SkillGroups=""matlab-programming"");");
            testCase.verifySubstring(testCase.configureArgs(), "--skill-group matlab-programming");
            testCase.verifyFalse(contains(testCase.configureArgs(), "matlab-core"));
            before = testCase.list();
            testCase.verifyError(@() evalc("agenticMATLAB_registerSkills(Scope=""user"", SkillGroups=""no-such-group"");"), ...
                "agenticMATLAB_registerSkills:unknownGroup");
            testCase.verifyEqual(testCase.list(), before);
        end

        function sharedGroupNameIsOnInBothToolkits(testCase)
            % The installer's --skill-group cannot tell them apart.
            for kit = ["matlab", "simulink"]
                folder = fullfile(testCase.Storage, "toolkits", kit + "-agentic-toolkit");
                file = fullfile(folder, "manifest.yaml");
                SetupFlowTest.put(file, string(fileread(file)) + newline + "  - name: control-systems");
                SetupFlowTest.put(fullfile(folder, "skills-catalog", "control-systems", kit + "-control", "SKILL.md"), "name: x");
            end
            testCase.runSetup(["matk", "satk"], "Install/Update");
            evalc("agenticMATLAB_registerSkills(Scope=""user"", SkillGroups=""control-systems"");");
            testCase.verifyTrue(all(isfolder(fullfile(testCase.Home, ".grok", "skills", ["matlab-control", "simulink-control"]))));
        end

        function missingToolkitIsNotNamed(testCase)
            % configure stops with an error for a toolkit that is not installed.
            testCase.runSetup(["matk", "satk"], "Install/Update");
            rmdir(fullfile(testCase.Storage, "toolkits", "simulink-agentic-toolkit"), "s");
            evalc("agentSetup.internal.installer.configure(""matlab-core"", ""user"", """");");
            testCase.verifyEqual(testCase.configuredToolkits(), "matlab-agentic-toolkit");
        end

        function oldNamesStillWork(testCase)
            testCase.addPolyspace();
            agentSetup.internal.util.autoAnswers("set", "Install/Update");
            out = evalc("info = setupMatlabAgents(""Cursor"", InstallerPath=testCase.Installer, " + ...
                "FixStartup=false, AskRegisterSkills=false, IncludePolyspace=true);");
            testCase.verifySubstring(out, "is now called agenticMATLAB_setup");
            testCase.verifyEqual(info.toolkits, ["matk", "satk", "patk"]);
            testCase.verifyEqual(info.mode, "Cursor");
            out = evalc("r = registerMatlabSkills(Scope=""user"", Choose=false, IncludePolyspace=false);");
            testCase.verifySubstring(out, "is now called agenticMATLAB_registerSkills");
            testCase.verifyEqual(unique(r.skills(:, 1)), ["MATK"; "SATK"]);
        end

        function savedPolyspacePreferenceIsKept(testCase)
            % Set by a version before the toolkits argument.
            setpref("MatlabAgenticToolkits", "IncludePolyspace", true);
            testCase.verifyTrue(any(agentSetup.internal.toolkit.remembered() == "patk"));
            testCase.runSetup("matk", "Install/Update");
            testCase.verifyFalse(ispref("MatlabAgenticToolkits", "IncludePolyspace"));
            testCase.verifyEqual(agentSetup.internal.toolkit.remembered(), "matk");
        end

        function logHasWhatIsShown(testCase)
            % Not in evalc, which turns the diary off.
            agentSetup.internal.util.autoAnswers("set", "Install/Update");
            info = agenticMATLAB_setup("matk", InstallerPath=testCase.Installer, FixStartup=false, AskRegisterSkills=false);
            files = dir(fullfile(testCase.Home, ".matlab-agentic-setup", "logs", "*.log"));
            testCase.assertNumElements(files, 1, "One log, also for the skills step.");
            testCase.verifyEqual(string(fullfile(files.folder, files.name)), info.logFile);
            txt = string(fileread(info.logFile));
            for part = ["Step 1", "Step 7", "Installing toolkits for R2026b", "Configuring Claude Code", ...
                    "Toolkits set up: MATLAB", "MATLAB: R" + version("-release")]
                testCase.verifySubstring(txt, part);
            end
            testCase.verifyEmpty(regexp(txt, "[\x08\x1B\r]", "once"), "Plain text.");
            testCase.verifyEqual(agentSetup.internal.logs.activeFile(), "");
            testCase.verifyEqual(string(get(0, "Diary")), "off");
        end

        function logHasTheError(testCase)
            SetupFlowTest.put(testCase.Installer, replace(string(fileread(testCase.Installer)), ...
                "echo 'Installing toolkits for R2026b'", "echo 'Disk is full'; exit 3"));
            agentSetup.internal.util.autoAnswers("set", "Install/Update");
            testCase.verifyError(@() agenticMATLAB_setup("matk", InstallerPath=testCase.Installer, FixStartup=false), ...
                "agenticMATLAB_setup:installFailed");
            files = dir(fullfile(testCase.Home, ".matlab-agentic-setup", "logs", "*.log"));
            testCase.assertNumElements(files, 1);
            txt = string(fileread(fullfile(files.folder, files.name)));
            testCase.verifySubstring(txt, "Disk is full");
            testCase.verifySubstring(txt, "Stopped by an error (agenticMATLAB_setup:installFailed)");
            testCase.verifySubstring(txt, "exited with code 3");
        end

        function installerLogGoesNextToIt(testCase)
            SetupFlowTest.put(testCase.Installer, replace(string(fileread(testCase.Installer)), ...
                ["echo 'Installing", "echo 'Configuring"], "echo '--log-folder'; " + ["echo 'Installing", "echo 'Configuring"]));
            testCase.runSetup("matk", "Install/Update");
            folder = fullfile(testCase.Home, ".matlab-agentic-setup", "logs", "mathworks-installer-logs");
            testCase.verifySubstring(testCase.configureArgs(), "--log-folder " + folder);
            testCase.verifySubstring(string(fileread(fullfile(testCase.Storage, "install-args.txt"))), "--log-folder " + folder);
        end

        function agentFoldersGoFirst(testCase)
            % An agent off the PATH (for example managed by a company portal): its
            % folder is searched first and is first on the PATH the installer gets.
            portal = string(fullfile(testCase.Home, "portal", "bin"));
            SetupFlowTest.put(fullfile(portal, "codex"), "#!/bin/sh" + newline);
            [~, out] = testCase.runSetup("matk", "Install/Update", "AgentFolders", portal);
            testCase.verifySubstring(out, "Agent folders");
            testCase.verifySubstring(out, fullfile(portal, "codex"));
            for cmd = ["install", "configure"]
                p = strtrim(string(fileread(fullfile(testCase.Storage, cmd + "-path.txt"))));
                testCase.verifyTrue(startsWith(p, portal + pathsep), cmd + " PATH: " + p);
            end
            testCase.verifyEqual(string(getpref("MatlabAgenticToolkits", "AgentFolders")), portal, ...
                "Saved for later runs.");
            % agenticMATLAB_registerSkills uses the saved folders.
            delete(fullfile(testCase.Storage, "configure-path.txt"));
            evalc("agenticMATLAB_registerSkills(Scope=""user"", Choose=false, ShowBanner=false);");
            p = strtrim(string(fileread(fullfile(testCase.Storage, "configure-path.txt"))));
            testCase.verifyTrue(startsWith(p, portal + pathsep), "register PATH: " + p);
        end

        function brokenAgentIsNotCalledSetUp(testCase)
            portal = string(fullfile(testCase.Home, "portal"));
            SetupFlowTest.put(fullfile(portal, "cursor"), "");
            SetupFlowTest.put(fullfile(testCase.Home, ".cursor", "mcp.json"), "{ broken");
            [info, out] = testCase.runSetup("matk", "Install/Update", "Agents", "Cursor", "AgentFolders", portal);
            cursor = info.agents(info.agents(:, 1) == "Cursor", :);
            testCase.verifyEqual(cursor(2), "Failed");
            testCase.verifySubstring(cursor(3), "mcp.json");
            testCase.verifyTrue(any(startsWith(info.warnings, "Step 5: ") & contains(info.warnings, "not valid JSON")), out);
            testCase.verifySubstring(extractAfter(out, "Next steps"), "Cursor was not set up completely", "Repeated at the end.");
        end

        function failedConfigureIsInTheResult(testCase)
            testCase.installerSaved("matlab-agentic-toolkit", "matlab-core");
            SetupFlowTest.put(testCase.Installer, replace(string(fileread(testCase.Installer)), ...
                "echo 'Configuring Claude Code ... done'", "echo 'Something went wrong'; exit 1"));
            info = testCase.runSetup("matk", "Install/Update");
            testCase.verifyEqual(info.agents(info.agents(:, 1) == "Claude Code", 2), "Failed", ...
                "status still lists it from an earlier run.");
        end

        function installerWarningsAreRepeated(testCase)
            % The installer can print a warning and still finish without an error.
            SetupFlowTest.put(testCase.Installer, replace(string(fileread(testCase.Installer)), ...
                "echo 'Installing toolkits for R2026b'", "echo 'Installing toolkits for R2026b'; echo '" + char(9888) + " Failed to install toolkits'"));
            info = testCase.runSetup("matk", "Install/Update");
            testCase.verifyTrue(any(info.warnings == "Step 4: The installer says: Failed to install toolkits"), strjoin(info.warnings, newline));
        end

        function skillsStepShowsTheResultOnce(testCase)
            [~, out] = testCase.runSetup("matk", ["Install/Update", "Review skills"], "AskRegisterSkills", true);
            testCase.verifyEqual(count(out, "  Result" + newline), 1, "The outer run shows it.");
            out = evalc("agenticMATLAB_registerSkills(Scope=""user"", Choose=false);");
            testCase.verifyEqual(count(out, "  Result" + newline), 1);
            testCase.verifySubstring(out, "No warnings.");
        end

        function laterWithoutSkillsWarns(testCase)
            delete(fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md"));
            [info, out] = testCase.runSetup("matk", ["Install/Update", "Later"], "AskRegisterSkills", true);
            result = extractAfter(out, "  Result" + newline);
            testCase.verifySubstring(result, "Skills: none registered.");
            testCase.verifySubstring(result, "1. Register skills, to get the most from your agents with MATLAB:");
            testCase.verifySubstring(result, "2. Restart MATLAB");
            testCase.verifyTrue(any(startsWith(info.warnings, "No skills were registered.")), strjoin(info.warnings, newline));
        end

        function laterWithBasicSkillsWarns(testCase)
            delete(fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md"));
            [info, out] = testCase.runSetup(["matk", "satk"], ["Install/Update", "Later"], "AskRegisterSkills", true);
            testCase.verifySubstring(out, "Skills: basic Simulink skills only.");
            testCase.verifyTrue(any(startsWith(info.warnings, "Only the basic Simulink skills were registered.")), ...
                strjoin(info.warnings, newline));
            testCase.verifyFalse(any(startsWith(info.warnings, "No skills")));
        end

        function keepingSkillsDoesNotWarn(testCase)
            [info, out] = testCase.runSetup("matk", ["Install/Update", "Keep my skills"], "AskRegisterSkills", true);
            testCase.verifySubstring(out, "Skills: 1 group, 2 skills (not changed).");
            testCase.verifyFalse(any(contains(info.warnings, "registered")), strjoin(info.warnings, newline));
            testCase.verifyFalse(contains(out, "1. Register skills"));
        end

        function notAskedDoesNotWarn(testCase)
            % AskRegisterSkills=false: still shown, but it was the user's own decision.
            delete(fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md"));
            [info, out] = testCase.runSetup("matk", "Install/Update");
            testCase.verifySubstring(out, "Skills: none registered.");
            testCase.verifySubstring(out, "1. Register skills");
            testCase.verifyFalse(any(contains(info.warnings, "skills were registered")));
            testCase.verifyFalse(contains(out, "[ ?? ] Register skills"));
        end

        function cancelChangesNothing(testCase)
            [~, out] = testCase.runSetup("matk", "Cancel", "Agents", "Cursor");
            testCase.verifySubstring(out, "Cancelled: nothing was changed.");
            testCase.verifyFalse(isfile(fullfile(testCase.Storage, "install-args.txt")));
            testCase.verifyFalse(isfolder(fullfile(testCase.Home, ".grok", "skills")));
        end

        function registerProjectScope(testCase)
            testCase.runSetup(["matk", "satk"], "Install/Update", "Agents", "GrokBuild");
            project = fullfile(testCase.Home, "project");
            mkdir(project);
            r = [];
            evalc("r = agenticMATLAB_registerSkills(Scope=""project"", ProjectFolder=project, Choose=false, ShowBanner=false);");
            testCase.verifyEqual(r.scope, "project");
            % A project gets the required groups only, unless it has its own extras.
            copies = @() sort(agentSetup.internal.skills.markedFolders(fullfile(project, ".grok", "skills"), ...
                agentSetup.internal.skills.marker()));
            testCase.verifyEqual(copies(), "simulink-demo");
            testCase.verifyEqual(r.grokFolder, string(fullfile(agentSetup.internal.util.javaCanonical(project), ".grok", "skills")));
            evalc("agenticMATLAB_registerSkills(Scope=""project"", ProjectFolder=project, SkillGroups=""matlab-programming"");");
            testCase.verifyEqual(copies(), ["matlab-demo-c", "simulink-demo"]);
            testCase.verifyFalse(contains(testCase.list(), "**matlab-programming** | matlab-demo-c | Yes"), "The main list stays.");
        end
    end
end
