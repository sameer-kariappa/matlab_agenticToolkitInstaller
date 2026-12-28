classdef Cursor < agentSetup.internal.agent.Agent
    % Cursor: the MCP server in ~/.cursor/mcp.json, skills in .cursor/skills.

    properties (Constant)
        Name = "Cursor"
        Product = "Cursor"
        Arg = "Cursor"
        Aliases = strings(1, 0)
        Key = "cursor"
        Folder = ".cursor"
        McpFileName = "mcp.json"
    end

    methods
        function app = locate(~)
            % Its "cursor" command in the AgentFolders, the app, or else the
            % command in the usual folders or on the PATH.
            import agentSetup.internal.util.*
            app = findCommand("cursor", false);
            if app ~= "", return; end
            if ismac
                for c = ["/Applications/Cursor.app", string(fullfile(homeFolder(), "Applications", "Cursor.app"))]
                    if isfolder(c), app = c; return; end
                end
            elseif ispc
                c = string(fullfile(getenv("LOCALAPPDATA"), "Programs", "cursor", "Cursor.exe"));
                if isfile(c), app = c; return; end
            end
            app = findCommand("cursor");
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

        function remind(~, home)
            % Cursor can also load Claude Code's and Codex's skill folders, which shows
            % the skills twice unless that is turned off.
            import agentSetup.internal.util.*
            others = strings(1, 0);
            folders = strings(1, 0);
            if isfolder(fullfile(home, ".claude", "skills")), others(end+1) = "Claude Code"; folders(end+1) = "~/.claude/skills"; end
            if isfolder(fullfile(home, ".codex", "skills")), others(end+1) = "Codex"; folders(end+1) = "~/.codex/skills"; end
            if isempty(others), return; end
            docs = "https://cursor.com/docs/skills#skill-directories";
            fprintf("\n");
            printNote("The skills are set up for Cursor and for " + strjoin(others, " and ") + ". Cursor can also load " + ...
                strjoin(folders, " and ") + ", so the skills might appear twice in Cursor.");
            fprintf("         Turn off Cursor loading other agents' skills:\n");
            fprintf("         Cursor Settings > Chat > Third-Party Imports > ""Include Third-Party Plugins, Skills, and Other Configs"".\n");
            fprintf("         For more details: <a href=""matlab:web('%s','-browser')"">%s</a>\n", docs, docs);
        end
    end
end
