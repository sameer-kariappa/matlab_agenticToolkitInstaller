classdef (Abstract) Agent < matlab.mixin.Heterogeneous
    % A coding agent that these scripts set up themselves, because the MathWorks
    % installer does not: how to find it, its MCP server entry and its skills folder.
    % agenticMATLAB_setup and agenticMATLAB_registerSkills loop over agentSetup.internal.agent.list.
    %
    % To add an agent: copy GrokBuild.m to a new class in this folder, fill in its
    % constant properties and methods, and add it to list.m. Nothing in the scripts
    % needs to change.

    properties (Abstract, Constant)
        Name         % its name in the output: "Grok Build"
        Product      % what is looked for, in "not found" messages: "Grok Build CLI"
        Arg          % its agenticMATLAB_setup argument: "GrokBuild"
        Aliases      % other accepted spellings of Arg: ["Grok Build", "Grok"]
        Key          % its field in the results of the scripts: "grok"
        Folder       % its folder in the home folder (and in projects): ".grok"
        McpFileName  % its MCP configuration file in Folder: "config.toml"
    end

    methods (Abstract)
        % Where the agent is installed, "" if it is not found.
        where = locate(obj)
        % Add or update the MCP server entry "name" in file: "already", "added",
        % "updated" or "failed", and a message (the backup, or why it failed).
        [result, msg] = setServer(obj, file, name, server, serverArgs)
        % Remove the entry "name" from file: whether it worked, and a message (the
        % backup, or why it failed).
        [ok, msg] = removeServer(obj, file, name)
        % Test: the entry "name" in file starts server. detail says what was found.
        [ok, detail] = checkServer(obj, file, name, server)
    end

    methods
        function file = mcpFile(obj, home)
            % Its MCP configuration file for all projects.
            file = string(fullfile(home, obj.Folder, obj.McpFileName));
        end

        function folder = skillsFolder(obj, root)
            % Its skills folder under root: the home folder, or a project folder.
            folder = string(fullfile(root, obj.Folder, "skills"));
        end

        function txt = homeFolderText(obj)
            % Its folder for all projects, as shown in the output: "~/.grok".
            txt = "~/" + obj.Folder;
        end

        function printManualEntry(~, ~, ~, ~, ~)
            % After setServer failed: show the entry to add by hand. (file, name,
            % server, serverArgs.) Shows nothing unless the agent says how.
        end

        function remind(~, ~)
            % A note printed after the skills are set up for all projects, for
            % example when other agents' skills can show twice (home is the home
            % folder). None by default.
        end
    end
end
