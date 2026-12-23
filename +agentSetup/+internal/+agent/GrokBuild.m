classdef GrokBuild < agentSetup.internal.agent.Agent
    % xAI's Grok Build CLI: the MCP server in ~/.grok/config.toml, skills in
    % .grok/skills. (It also reads .claude/skills and .cursor/skills, but loads a
    % skill name only once, so these copies add no duplicates.)

    properties (Constant)
        Name = "Grok Build"
        Product = "Grok Build CLI"
        Arg = "GrokBuild"
        Aliases = ["Grok Build", "Grok"]
        Key = "grok"
        Folder = ".grok"
        McpFileName = "config.toml"
    end

    methods
        function exe = locate(~)
            % A "grok" command in the AgentFolders; ~/.grok/bin, where its installer
            % puts it; otherwise a "grok" command on
            % the PATH, unless that is the unrelated npm package of the same name (a
            % link into node_modules).
            import agentSetup.internal.util.*
            exe = findCommand("grok", false);
            if exe ~= "", return; end
            exe = string(fullfile(homeFolder(), ".grok", "bin", ternary(ispc, "grok.exe", "grok")));
            if isfile(exe), return; end
            exe = findCommand("grok");
            if exe == "", return; end
            try
                real = string(java.nio.file.Paths.get(char(exe), javaArray("java.lang.String", 0)).toRealPath( ...
                    javaArray("java.nio.file.LinkOption", 0)).toString());
            catch
                real = exe;
            end
            if contains(real, "node_modules"), exe = ""; end
        end

        function [result, msg] = setServer(~, file, name, server, serverArgs)
            [result, msg] = agentSetup.internal.toml.setServer(file, name, server, serverArgs);
        end

        function [ok, msg] = removeServer(~, file, name)
            [ok, msg] = agentSetup.internal.toml.removeServer(file, name);
        end

        function [ok, detail] = checkServer(~, file, name, server)
            [ok, detail] = agentSetup.internal.toml.checkServer(file, name, server);
        end

        function printManualEntry(~, file, name, server, serverArgs)
            import agentSetup.internal.util.*
            printInfo("Add this table to " + file + " yourself:");
            txt = agentSetup.internal.toml.serverTableText(name, server, serverArgs);
            fprintf("\n%s\n\n", strjoin("    " + txt, newline));
        end
    end
end
