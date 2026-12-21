% Internal code of setupMatlabAgents and registerMatlabSkills
%
% Not meant to be called directly: these can change between versions.
%
% Namespaces
%   agent     - The agents these scripts set up themselves, not the MathWorks
%               installer: Agent (base class), Cursor, GrokBuild, and list, the
%               agents set up. To add an agent, see docs/Add-an-Agent.md.
%   installer - The MathWorks Agentic Toolkit Installer: download, status, what it
%               installed and set up (state.yaml), configure, and Claude Code's MCP check.
%   catalog   - The toolkits' skill groups and skills, installed or on GitHub.
%   polyspace - The opt-in Polyspace toolkit (IncludePolyspace): the pop-up and the check.
%   skills    - The skills lists (chosenMatlabSkills.md), the skill group window
%               (choose, chooseGroups) and the skill copies made for the agents
%               in agent.list.
%   platform  - Operating system and the MATLAB release of MatlabRoot.
%   json      - The MCP server entry in JSON configuration files (Cursor).
%   toml      - The MCP server table in TOML configuration files (Grok Build).
%   yaml      - A minimal reader for the installer's state.yaml.
%   legacy    - Installations made before the current setup. Removable: see
%               help agentSetup.internal.legacy.
%   util      - Output, questions (askChoice; tests answer with autoAnswers), paths.
%
% Functions
%   agentFolders - Extra folders searched for the agents' commands (AgentFolders).
%   parseAgents  - What setupMatlabAgents(agents) sets up.
%   savedMode    - "all" or "Cursor": the mode setupMatlabAgents last ran in.
%   savedPref    - A path saved by an earlier setupMatlabAgents run.
%
% Tests: tests/runAgentSetupTests.
