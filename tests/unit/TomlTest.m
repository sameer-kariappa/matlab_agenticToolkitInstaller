classdef TomlTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.toml: editing one [mcp_servers.<name>] table in
    % a TOML configuration file (such as Grok Build's config.toml).

    properties
        File string
        Server = "/opt/toolkits/bin/matlab-mcp-server"
        Args = ["--extension-file", "/opt/toolkits/tools.json"]
    end

    methods (TestClassSetup)
        function addRepoToPath(testCase)
            root = fileparts(fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (TestMethodSetup)
        function makeFolder(testCase)
            d = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            testCase.File = fullfile(d, ".grok", "config.toml");
        end
    end

    methods
        function write(testCase, lines)
            if ~isfolder(fileparts(testCase.File)), mkdir(fileparts(testCase.File)); end
            agentSetup.internal.util.writeText(testCase.File, strjoin(lines, newline) + newline);
        end

        function lines = read(testCase)
            lines = splitlines(strip(string(fileread(testCase.File)), "right"));
        end
    end

    methods (Test)
        function quoteUsesLiteralStrings(testCase)
            import agentSetup.internal.toml.quote
            testCase.verifyEqual(quote("C:\Users\a b\x.exe"), "'C:\Users\a b\x.exe'");
            testCase.verifyEqual(quote("it's"), """it's""");
            testCase.verifyEqual(quote("it's C:\x ""q"""), """it's C:\\x \""q\""""");
        end

        function tableOwnersHandlesOneLine(testCase)
            % A one-line file once broke the regexp (it returned no cell array).
            testCase.verifyEqual(agentSetup.internal.toml.tableOwners("[mcp_servers.matlab]"), "matlab");
            testCase.verifyEqual(agentSetup.internal.toml.tableOwners("model = 1"), "");
        end

        function tableOwnersFollowsSubTablesAndQuotes(testCase)
            lines = ["model = 1"; "[mcp_servers.matlab]"; "command = 'x'"; "[mcp_servers.matlab.env]"; ...
                "A = '1'"; "[mcp_servers.""my server""]"; "[compat.cursor]"; "skills = false"];
            testCase.verifyEqual(agentSetup.internal.toml.tableOwners(lines), ...
                [""; "matlab"; "matlab"; "matlab"; "matlab"; "my server"; ""; ""]);
        end

        function serverTableSplits(testCase)
            txt = strjoin(["a = 1"; "[mcp_servers.matlab]"; "command = 'x'"; "[other]"; "b = 2"], newline);
            [rest, table] = agentSetup.internal.toml.serverTable(txt, "matlab");
            testCase.verifyEqual(table, ["[mcp_servers.matlab]"; "command = 'x'"]);
            testCase.verifyEqual(rest, strjoin(["a = 1"; "[other]"; "b = 2"], newline));
        end

        function newFileIsCreated(testCase)
            [result, msg] = agentSetup.internal.toml.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "added");
            testCase.verifyEqual(msg, "");
            testCase.verifyEqual(testCase.read(), ["[mcp_servers.matlab]"; "command = '" + testCase.Server + "'"; ...
                "args = ['--extension-file', '/opt/toolkits/tools.json']"]);
        end

        function oldTableIsReplacedOthersKept(testCase)
            testCase.write(["model = ""grok-4"""; ""; "[mcp_servers.github]"; "command = ""gh"""; ""; ...
                "[mcp_servers.matlab]"; "command = ""/old"""; ""; "[mcp_servers.matlab.env]"; "A = ""1"""; ""; ...
                "[compat.cursor]"; "skills = false"]);
            [result, msg] = agentSetup.internal.toml.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "updated");
            testCase.verifySubstring(msg, "Backup: ");
            lines = testCase.read();
            testCase.verifyEqual(lines(1:7), ["model = ""grok-4"""; ""; "[mcp_servers.github]"; "command = ""gh"""; ""; ...
                "[compat.cursor]"; "skills = false"]);
            testCase.verifyFalse(any(contains(lines, ["/old", "[mcp_servers.matlab.env]"])));
            testCase.verifyTrue(agentSetup.internal.toml.checkServer(testCase.File, "matlab", testCase.Server));
            result = agentSetup.internal.toml.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "already");
            testCase.verifyEqual(numel(dir(testCase.File + ".bak_*")), 1);
        end

        function checkServerReportsWhatItFinds(testCase)
            import agentSetup.internal.toml.checkServer
            [ok, detail] = checkServer(testCase.File, "matlab", testCase.Server);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(detail, "no ");
            testCase.write(["[mcp_servers.other]"; "command = 'x'"]);
            [ok, detail] = checkServer(testCase.File, "matlab", testCase.Server);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(detail, "no ""matlab"" entry");
            testCase.write(["[mcp_servers.matlab]"; "command = ""/elsewhere"""]);
            [ok, detail] = checkServer(testCase.File, "matlab", testCase.Server);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(detail, "points elsewhere");
        end
    end
end
