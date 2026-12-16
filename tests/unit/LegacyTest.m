classdef LegacyTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.legacy: finding and removing what older setups
    % left behind, in a fake home folder. Nothing outside temporary folders changes.

    properties
        Home string
        Plat struct
        Storage string
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function makeFakeHome(testCase)
            import matlab.unittest.fixtures.*
            testCase.Home = testCase.applyFixture(TemporaryFolderFixture).Folder;
            testCase.Plat = struct("home", testCase.Home, "isMac", ismac, "isWindows", ispc);
            testCase.applyFixture(EnvironmentVariableFixture( ...
                agentSetup.internal.util.ternary(ispc, "USERPROFILE", "HOME"), testCase.Home));
            if ispc   % VS Code's mcp.json is under %APPDATA% on Windows
                testCase.applyFixture(EnvironmentVariableFixture("APPDATA", fullfile(testCase.Home, "AppData")));
            end
            % Installed toolkits with one MathWorks skill, "matlab-demo-skill".
            testCase.Storage = fullfile(testCase.Home, "storage");
            skill = fullfile(testCase.Storage, "toolkits", "matlab-agentic-toolkit", "skills-catalog", ...
                "matlab-core", "matlab-demo-skill");
            mkdir(skill);
            agentSetup.internal.util.writeText(fullfile(skill, "SKILL.md"), "---" + newline + "name: x" + newline);
        end
    end

    methods
        function f = file(testCase, varargin)
            % Path under the fake home; creates the folder above it.
            f = fullfile(testCase.Home, varargin{:});
            if ~isfolder(fileparts(f)), mkdir(fileparts(f)); end
        end

        function put(testCase, txt, varargin)
            agentSetup.internal.util.writeText(testCase.file(varargin{:}), txt);
        end

        function link(testCase, target, varargin)
            testCase.assumeFalse(ispc, "Making symbolic links on Windows needs admin rights or Developer Mode, so these run on macOS and Linux.");
            p = testCase.file(varargin{:});
            st = system(sprintf("ln -s '%s' '%s'", target, p));
            testCase.assumeEqual(st, 0, "Could not make a symbolic link.");
        end

        function assumeNoOldAddOns(testCase)
            % removePreviousInstall would act on the real MATLAB: run it only when
            % there is nothing real for it to remove.
            testCase.assumeEqual(exist("setupAgenticToolkit", "file"), 0, ...
                "setupAgenticToolkit is on the path: removePreviousInstall would run its uninstall.");
            names = strings(0, 1);
            try
                names = string(matlab.addons.installedAddons().Name);
            catch
            end
            testCase.assumeFalse(any(ismember(["MathWorks Agentic Toolkit Setup", "MATLAB MCP Core Server Toolbox"], names)), ...
                "An old add-on is installed: removePreviousInstall would uninstall it.");
        end
    end

    methods (Test)
        function oldInstallPaths(testCase)
            import agentSetup.internal.legacy.isOldInstallPath
            testCase.verifyEqual(isOldInstallPath(["/Users/a/.matlab/agentic-toolkits/x", ...
                "C:\Users\a\.simulink-agentic-toolkit\skills", "/Users/a/.local/bin/matlab-mcp-core-server", ...
                "/Users/a/Library/Application Support/MathWorks/Agentic Toolkits/v1/bin/matlab-mcp-server"]), ...
                [true, true, true, false]);
        end

        function oldTomlServersAreRemoved(testCase)
            txt = strjoin(["model = 1"; "[mcp_servers.old]"; "command = '/Users/a/.local/bin/matlab-mcp-core-server'"; ...
                "[mcp_servers.old.env]"; "A = '1'"; "[mcp_servers.keep]"; "command = 'gh'"], newline);
            [out, removed] = agentSetup.internal.legacy.removeTomlServers(txt);
            testCase.verifyEqual(removed, "old");
            testCase.verifyEqual(out, strjoin(["model = 1"; "[mcp_servers.keep]"; "command = 'gh'"], newline));
        end

        function oldJsonEntriesAreRemovedAtAnyLevel(testCase)
            old = '{"command": "/Users/a/.local/bin/matlab-mcp-core-server"}';
            testCase.put("{""mcpServers"": {""matlab"": " + old + ", ""github"": {""command"": ""gh""}}, " + ...
                """projects"": {""/p"": {""mcpServers"": {""m2"": " + old + "}}}}", ".claude.json");
            f = testCase.file(".claude.json");
            [removed, msg] = agentSetup.internal.legacy.removeOldMcpEntries(f);
            testCase.verifyEqual(sort(removed), ["m2", "matlab"]);
            testCase.verifyEqual(msg, "");
            cfg = jsondecode(fileread(f));
            testCase.verifyEqual(fieldnames(cfg.mcpServers), {'github'});
            testCase.verifyEmpty(fieldnames(cfg.projects.x_p.mcpServers));
            testCase.verifyNumElements(dir(f + ".bak_*"), 1);
        end

        function jsonWithoutOldEntriesIsUntouched(testCase)
            testCase.put('{"mcpServers": {"github": {"command": "gh"}}}', ".cursor", "mcp.json");
            f = testCase.file(".cursor", "mcp.json");
            removed = agentSetup.internal.legacy.removeOldMcpEntries(f);
            testCase.verifyEmpty(removed);
            testCase.verifyEmpty(dir(f + ".bak_*"));
        end

        function invalidJsonIsReportedNotChanged(testCase)
            bad = "{ ""mcpServers"": { ""m"": ""/Users/a/.local/bin/matlab-mcp-core-server"" ";
            testCase.put(bad, ".claude.json");
            [removed, msg] = agentSetup.internal.legacy.removeOldMcpEntries(testCase.file(".claude.json"));
            testCase.verifyEmpty(removed);
            testCase.verifySubstring(msg, "not valid JSON");
            testCase.verifyEqual(string(fileread(testCase.file(".claude.json"))), bad);
        end

        function mathworksSkillNamesFromToolkits(testCase)
            testCase.verifyEqual(agentSetup.internal.legacy.mathworksSkillNames(testCase.Plat, testCase.Storage), ...
                "matlab-demo-skill");
            testCase.verifyEmpty(agentSetup.internal.legacy.mathworksSkillNames(testCase.Plat, ""));
        end

        function findAndRemovePreviousInstall(testCase)
            import agentSetup.internal.legacy.*
            testCase.assumeNoOldAddOns();
            % The old setups' folders and MCP server.
            testCase.put("x", ".matlab", "agentic-toolkits", "README.md");
            testCase.put("x", ".simulink-agentic-toolkit", "skills", "old-skill", "SKILL.md");
            testCase.put("x", ".local", "bin", "matlab-mcp-core-server");
            % Agent MCP entries that start the old server, next to entries that stay.
            server = string(testCase.file(".local", "bin", "matlab-mcp-core-server"));
            testCase.put(jsonencode(struct("mcpServers", struct("matlab", struct("command", server), ...
                "github", struct("command", "gh")))), ".claude.json");
            testCase.put(strjoin(["[mcp_servers.matlab]"; "command = '" + server + "'"; "[mcp_servers.keep]"; ...
                "command = 'gh'"], newline), ".codex", "config.toml");
            % Skills: an unmarked copy of a MathWorks skill (moved to a backup), a marked
            % copy and another skill (both kept).
            testCase.put("x", ".claude", "skills", "matlab-demo-skill", "SKILL.md");
            testCase.put("", ".codex", "skills", "matlab-demo-skill", ".mathworks-managed");
            testCase.put("x", ".claude", "skills", "my-own-skill", "SKILL.md");
            mw = mathworksSkillNames(testCase.Plat, testCase.Storage);

            found = findPreviousInstall(testCase.Plat, mw);
            testCase.verifyEqual(sort(found(:, 1)).', sort(["setupAgenticToolkit install folder", ...
                "Agent-driven setup folder", "Agent-driven setup MCP server", ...
                "1 unmarked copy(s) of MathWorks skills", "MCP server entry for the old install", ...
                "MCP server entry for the old install"]));

            remaining = removePreviousInstall(testCase.Plat, mw);
            testCase.verifyEmpty(remaining);
            testCase.verifyFalse(isfolder(testCase.file(".matlab", "agentic-toolkits")));
            testCase.verifyFalse(isfolder(testCase.file(".simulink-agentic-toolkit")));
            testCase.verifyFalse(isfile(server));
            cfg = jsondecode(fileread(testCase.file(".claude.json")));
            testCase.verifyEqual(fieldnames(cfg.mcpServers), {'github'});
            testCase.verifyEqual(string(fileread(testCase.file(".codex", "config.toml"))), ...
                strjoin(["[mcp_servers.keep]"; "command = 'gh'"], newline));
            testCase.verifyFalse(isfolder(testCase.file(".claude", "skills", "matlab-demo-skill")));
            backups = dir(fullfile(testCase.Home, ".claude", "skills-backup", "*", "matlab-demo-skill"));
            testCase.verifyNotEmpty(backups, "The unmarked copy is moved to skills-backup, not deleted.");
            testCase.verifyTrue(isfolder(testCase.file(".codex", "skills", "matlab-demo-skill")));
            testCase.verifyTrue(isfolder(testCase.file(".claude", "skills", "my-own-skill")));
        end

        function linksIntoOldInstallAreRemoved(testCase)
            import agentSetup.internal.legacy.*
            testCase.assumeNoOldAddOns();
            target = testCase.file(".simulink-agentic-toolkit", "skills", "old-skill");
            mkdir(target);
            testCase.link(target, ".claude", "skills", "old-skill");
            links = listLinks(fullfile(testCase.Home, ".claude", "skills"));
            testCase.verifyEqual(links(:, 2), string(target));
            found = findPreviousInstall(testCase.Plat, strings(1, 0));
            testCase.verifyTrue(any(found(:, 1) == "1 skill link(s) to the old install"));
            testCase.verifyEmpty(removePreviousInstall(testCase.Plat, strings(1, 0)));
            testCase.verifyEmpty(listLinks(fullfile(testCase.Home, ".claude", "skills")));
        end

        function cleanUpOldSetupRemovesOnlyOurs(testCase)
            skills = fullfile(testCase.Home, ".cursor", "skills");
            toolkits = fullfile(testCase.Storage, "toolkits");
            testCase.put("", ".cursor", "skills", "copied", ".copied-by-setup");
            testCase.put("", ".cursor", "skills", "managed", ".mathworks-managed");
            testCase.put("x", ".cursor", "skills", "mine", "SKILL.md");
            n = agentSetup.internal.legacy.cleanUpOldSetup(skills, toolkits);
            testCase.verifyEqual(n, 1);
            testCase.verifyFalse(isfolder(fullfile(skills, "copied")));
            testCase.verifyTrue(isfolder(fullfile(skills, "managed")));
            testCase.verifyTrue(isfolder(fullfile(skills, "mine")));
        end

        function cleanUpOldSetupRemovesCatalogLinks(testCase)
            skills = fullfile(testCase.Home, ".claude", "skills");
            catalog = fullfile(testCase.Storage, "toolkits", "matlab-agentic-toolkit", "skills-catalog", ...
                "matlab-core", "matlab-demo-skill");
            testCase.link(catalog, ".claude", "skills", "matlab-demo-skill");
            testCase.link(testCase.file("elsewhere"), ".claude", "skills", "other-link");
            n = agentSetup.internal.legacy.cleanUpOldSetup(skills, fullfile(testCase.Storage, "toolkits"));
            testCase.verifyEqual(n, 1);
            links = agentSetup.internal.legacy.listLinks(skills);
            testCase.verifyEqual(links(:, 1), string(fullfile(skills, "other-link")));
            testCase.verifyTrue(isfile(fullfile(catalog, "SKILL.md")), "The link target is never deleted.");
        end

        function oldSkillListsAreMerged(testCase)
            head = ["# MATLAB skills"; ""; "## MATLAB Agentic Toolkit (MATK): MATK-2026.12.a"; ""; ...
                "| Group | Skills | Use |"; "|---|---|---|"];
            claudeList = [head; "| **matlab-core** | a, b | Yes |"; "| **matlab-app-building** | c | No |"; ...
                "| **matlab-programming** | d | No |"; ""; "## Change history"; ""; "### 2026-12-01"; "- first"];
            cursorList = [head; "| **matlab-core** | a, b | No |"; "| **matlab-app-building** | c | Yes |"; ...
                "| **matlab-programming** | d | No |"];
            old = [testCase.file(".claude", "claudeMatlabSkills.md"), testCase.file(".agents", "cursorMatlabSkills.md")];
            writelines(claudeList, old(1));
            writelines(cursorList, old(2));
            target = fullfile(testCase.Home, ".agents", "chosenMatlabSkills.md");
            agentSetup.internal.legacy.mergeOldLists(target, old);
            testCase.verifyFalse(any(isfile(old)), "The old lists are removed.");
            choices = agentSetup.internal.skills.readChoices(target);
            testCase.verifyEqual(string(choices("matk/matlab-core")), "Yes");
            testCase.verifyEqual(string(choices("matk/matlab-app-building")), "Yes");
            testCase.verifyEqual(string(choices("matk/matlab-programming")), "No");
            testCase.verifyTrue(contains(fileread(target), "### 2026-12-01"), "The list with a history is the start.");
            % Once the new list exists, old lists are left alone.
            writelines(cursorList, old(2));
            agentSetup.internal.legacy.mergeOldLists(target, old);
            testCase.verifyTrue(isfile(old(2)));
        end

        function startupFileIsOnlyReadWithoutFix(testCase)
            folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            f = fullfile(folder, "startup.m");
            txt = "addpath('/Users/a/.matlab/agentic-toolkits/simulink-agentic-toolkit')" + newline + "satk_initialize" + newline;
            agentSetup.internal.util.writeText(f, txt);
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(folder));
            out = evalc("agentSetup.internal.legacy.checkStartupFile(false)");
            testCase.verifySubstring(out, "FixStartup = false");
            testCase.verifyEqual(string(fileread(f)), txt);
        end

        function oldSkillMarker(testCase)
            testCase.verifyEqual(agentSetup.internal.legacy.oldSkillMarker(), ".matlab-customInstaller-managed");
        end
    end
end
