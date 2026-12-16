classdef JsonTest < matlab.unittest.TestCase
    % Tests for agentSetup.internal.json: editing one MCP server entry in a JSON
    % configuration file (such as Cursor's mcp.json) while keeping the rest.

    properties
        Folder string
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
            testCase.Folder = testCase.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture).Folder;
            testCase.File = fullfile(testCase.Folder, ".cursor", "mcp.json");
        end
    end

    methods
        function write(testCase, txt)
            if ~isfolder(fileparts(testCase.File)), mkdir(fileparts(testCase.File)); end
            agentSetup.internal.util.writeText(testCase.File, txt);
        end

        function cfg = read(testCase)
            cfg = jsondecode(fileread(testCase.File));
        end

        function n = backups(testCase)
            n = numel(dir(testCase.File + ".bak_*"));
        end

        function verifyEntry(testCase, server, args)
            e = testCase.read().mcpServers.matlab;
            testCase.verifyEqual(string(e.type), "stdio");
            testCase.verifyEqual(string(e.command), server);
            testCase.verifyEqual(string(e.args(:)).', args);
        end
    end

    methods (Test)
        function newFileIsCreated(testCase)
            [result, msg] = agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "added");
            testCase.verifyEqual(msg, "");
            testCase.verifyEntry(testCase.Server, testCase.Args);
            testCase.verifyEqual(testCase.backups(), 0);
        end

        function otherServersAndSettingsAreKept(testCase)
            testCase.write('{"theme": "dark", "mcpServers": {"github": {"command": "gh", "args": ["mcp"]}}}');
            result = agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "added");
            cfg = testCase.read();
            testCase.verifyEqual(cfg.theme, 'dark');
            testCase.verifyEqual(cfg.mcpServers.github.command, 'gh');
            testCase.verifyEntry(testCase.Server, testCase.Args);
            testCase.verifyEqual(testCase.backups(), 1);
        end

        function oldEntryIsUpdatedThenAlready(testCase)
            testCase.write('{"mcpServers": {"matlab": {"command": "/old/server", "args": []}, "x": {"command": "y"}}}');
            result = agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "updated");
            testCase.verifyEntry(testCase.Server, testCase.Args);
            testCase.verifyEqual(testCase.read().mcpServers.x.command, 'y');
            [result, msg] = agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyEqual(result, "already");
            testCase.verifyEqual(msg, "");
            testCase.verifyEqual(testCase.backups(), 1);
        end

        function mcpServersIsAddedWhenMissing(testCase)
            for start = ["{}", "{ }", '{"theme": "dark"}']
                testCase.write(start);
                result = agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
                testCase.verifyEqual(result, "added", start);
                testCase.verifyEntry(testCase.Server, testCase.Args);
            end
        end

        function windowsPathsSurvive(testCase)
            server = "C:\Users\a b\AppData\Local\bin\matlab-mcp-server.exe";
            args = ["--extension-file", "C:\Users\a b\tools.json"];
            agentSetup.internal.json.setServer(testCase.File, "matlab", server, args);
            testCase.verifyEntry(server, args);
        end

        function badFilesAreLeftAlone(testCase)
            for bad = ["{not json", "[1, 2]"]
                testCase.write(bad);
                [result, msg] = agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
                testCase.verifyEqual(result, "failed", bad);
                testCase.verifyNotEqual(msg, "");
                testCase.verifyEqual(string(fileread(testCase.File)), bad);
            end
        end

        function checkServerReportsWhatItFinds(testCase)
            import agentSetup.internal.json.checkServer
            [ok, detail] = checkServer(testCase.File, "matlab", testCase.Server);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(detail, "no ");
            testCase.write('{"mcpServers": {"other": {}}}');
            [ok, detail] = checkServer(testCase.File, "matlab", testCase.Server);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(detail, "no valid ""matlab"" entry");
            agentSetup.internal.json.setServer(testCase.File, "matlab", "/elsewhere", testCase.Args);
            [ok, detail] = checkServer(testCase.File, "matlab", testCase.Server);
            testCase.verifyFalse(ok);
            testCase.verifySubstring(detail, "points elsewhere");
            agentSetup.internal.json.setServer(testCase.File, "matlab", testCase.Server, testCase.Args);
            testCase.verifyTrue(checkServer(testCase.File, "matlab", testCase.Server));
        end

        function matchingBraceSkipsStrings(testCase)
            c = '{"a": "}{[", "b": {"c": [1, {}]}} tail';
            testCase.verifyEqual(agentSetup.internal.json.matchingBrace(c, 1), find(c == '}', 1, "last"));
            testCase.verifyEqual(agentSetup.internal.json.matchingBrace('{"a": 1', 1), 0);
        end

        function keyObjectFindsOnlyDirectMembers(testCase)
            c = '{"x": {"mcpServers": {"inner": 1}}, "mcpServers": {"outer": {}}}';
            [s, e] = agentSetup.internal.json.keyObject(c, 1, "mcpServers");
            testCase.verifyEqual(c(s:e), '{"outer": {}}');
            [s, e] = agentSetup.internal.json.keyObject(c, 1, "missing");
            testCase.verifyEqual([s, e], [0, 0]);
        end

        function objectMembersListsObjectValues(testCase)
            c = '{"a": 1, "b": {"x": {}}, "c": "{", "d": {}}';
            [keys, members] = agentSetup.internal.json.objectMembers(c, 1);
            testCase.verifyEqual(keys, ["b", "d"]);
            testCase.verifyEqual(c(members(1, 2):members(1, 3)), '{"x": {}}');
        end

        function deleteMemberKeepsValidJson(testCase)
            base = '{"a": {}, "b": {"x": 1}, "c": {}}';
            for name = ["a", "b", "c"]
                [keys, members] = agentSetup.internal.json.objectMembers(base, 1);
                k = find(keys == name);
                out = agentSetup.internal.json.deleteMember(base, members(k, 1), members(k, 3));
                cfg = jsondecode(out);
                testCase.verifyEqual(string(fieldnames(cfg)).', setdiff(["a", "b", "c"], name, "stable"), name);
            end
            only = '{"a": {}}';
            [~, members] = agentSetup.internal.json.objectMembers(only, 1);
            out = agentSetup.internal.json.deleteMember(only, members(1, 1), members(1, 3));
            testCase.verifyEqual(fieldnames(jsondecode(out)), cell(0, 1));
        end
    end
end
