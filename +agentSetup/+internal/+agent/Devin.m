classdef Devin < agentSetup.internal.agent.Agent
    % Devin CLI and Devin Desktop. Devin Desktop runs its own copy of the Devin
    % agent, which reads the same files as the CLI: the MCP server in
    % ~/.config/devin/mcp_config.json and skills in ~/.config/devin/skills
    % (Windows: %APPDATA%\devin), and .devin/skills in projects. Devin before
    % v3000.3 kept MCP servers in config.json instead: not supported.
    %
    % Devin also loads the skills and MCP servers of Claude Code, Cursor, Codex and
    % GitHub Copilot unless the user turns that off (read_config_from in
    % ~/.config/devin/config.json). These scripts never change that setting: remind
    % says how.

    properties (Constant)
        Name = "Devin"
        Product = "Devin CLI or Devin Desktop"
        Arg = "Devin"
        Aliases = ["Devin CLI", "Devin Desktop"]
        Key = "devin"
        Folder = ".devin"
        McpFileName = "mcp_config.json"
    end

    properties (Constant, Access = private)
        % Its settings for loading other agents' setup, and the keys to turn off.
        ImportsDocs = "https://docs.devin.ai/cli/reference/configuration/read-config-from"
        ImportKeys = ["claude", "cursor", "codex", "copilot"]
        ImportNames = ["Claude Code", "Cursor", "Codex", "GitHub Copilot"]
        ImportFolders = [".claude", ".cursor", ".codex", ".copilot"]
    end

    methods
        function exe = locate(~)
            % A "devin" command in the AgentFolders; where Devin's install script
            % puts it; a "devin" command on the PATH (as Homebrew's); otherwise the
            % copy of the agent inside Devin Desktop.
            import agentSetup.internal.util.*
            exe = findCommand("devin", false);
            if exe ~= "", return; end
            if ispc
                c = fullfile(getenv("LOCALAPPDATA"), "devin", "bin", "devin.exe");
            else
                c = fullfile(homeFolder(), ".local", "bin", "devin");
            end
            if isfile(c), exe = string(c); return; end
            exe = findCommand("devin");
            if exe ~= "", return; end
            if ismac
                for app = ["/Applications/Devin.app", string(fullfile(homeFolder(), "Applications", "Devin.app"))]
                    c = fullfile(app, "Contents", "Resources", "app", "extensions", "windsurf", "devin", "bin", "devin");
                    if isfile(c), exe = string(c); return; end
                end
            end
        end

        function folder = configFolder(~, home)
            % Its folder for all projects: ~/.config/devin, or %APPDATA%\devin on
            % Windows.
            if ispc
                appData = string(getenv("APPDATA"));
                if appData == "", appData = string(fullfile(home, "AppData", "Roaming")); end
                folder = string(fullfile(appData, "devin"));
            else
                folder = string(fullfile(home, ".config", "devin"));
            end
        end

        function file = mcpFile(obj, home)
            file = string(fullfile(obj.configFolder(home), obj.McpFileName));
        end

        function folder = skillsFolder(obj, root)
            % In the home folder: <configFolder>/skills. In a project: .devin/skills.
            import agentSetup.internal.util.*
            if samePath(root, homeFolder())
                folder = string(fullfile(obj.configFolder(root), "skills"));
            else
                folder = string(fullfile(root, obj.Folder, "skills"));
            end
        end

        function txt = homeFolderText(~)
            import agentSetup.internal.util.*
            txt = ternary(ispc, "%APPDATA%\devin", "~/.config/devin");
        end

        function [result, msg] = setServer(~, file, name, server, serverArgs)
            [result, msg] = agentSetup.internal.json.setServer(file, name, server, serverArgs);
        end

        function [ok, msg] = removeServer(~, file, name)
            [ok, msg] = agentSetup.internal.json.removeServer(file, name);
        end

        function [ok, detail] = checkServer(~, file, name, server)
            [ok, detail] = agentSetup.internal.json.checkServer(file, name, server);
        end

        function printManualEntry(~, file, name, server, serverArgs)
            import agentSetup.internal.util.*
            printInfo("Add this entry under ""mcpServers"" in " + file + " yourself:");
            txt = """" + name + """: " + agentSetup.internal.json.serverEntryText(server, serverArgs);
            fprintf("\n%s\n\n", strjoin("    " + splitlines(strtrim(txt)), newline));
        end

        function remind(obj, home)
            % Devin also loads the skills of Claude Code, Cursor, Codex and GitHub
            % Copilot, so the skills show more than once when those are set up too.
            % Say how to turn that off; never change the user's setting.
            import agentSetup.internal.util.*
            has = arrayfun(@(f) isfolder(fullfile(home, f, "skills")), obj.ImportFolders);
            if ~any(has), return; end
            settings = string(fullfile(obj.configFolder(home), "config.json"));
            names = obj.ImportNames(has);
            if numel(names) > 1, names = [strjoin(names(1:end-1), ", "), names(end)]; end
            fprintf("\n");
            printNote("The skills are set up for Devin and for " + strjoin(names, " and ") + ...
                ". Devin also loads those agents' skills, so the skills might appear more than once in Devin.");
            fprintf("         To turn off Devin loading other agents' skills, rules and MCP servers, add to %s:\n", settings);
            fprintf("\n%s\n\n", obj.importsText());
            fprintf("         For more details: <a href=""matlab:web('%s','-browser')"">%s</a>\n", obj.ImportsDocs, obj.ImportsDocs);
        end

        function txt = importsText(obj)
            % The read_config_from setting that turns off every import of the
            % MathWorks skills.
            txt = "             ""read_config_from"": { " + strjoin("""" + obj.ImportKeys + """: false", ", ") + " }";
        end
    end
end
