% Internal code of agenticMATLAB_setup, agenticMATLAB_registerSkills and agenticMATLAB_selfUpdate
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
%   toolkit   - The toolkits to set up: the argument, the window, the remembered choice.
%   polyspace - The Polyspace toolkit: the check for Polyspace, and its MCP server.
%   skills    - The skills lists (chosenMatlabSkills.md), the skill group window
%               (choose, chooseGroups), the question at the end of setup (questionText,
%               askNow) and the skill copies made for the agents in agent.list.
%   platform  - Operating system and the MATLAB release of MatlabRoot.
%   json      - The MCP server entry in JSON configuration files (Cursor).
%   toml      - The MCP server table in TOML configuration files (Grok Build).
%   yaml      - A minimal reader for the installer's state.yaml.
%   logs      - The log file of each run (~/.matlab-agentic-setup/logs).
%   selfupdate - Update these scripts from their latest release.
%   legacy    - Installations made before the current setup. Removable: see
%               help agentSetup.internal.legacy.
%   util      - Output, questions (askChoice; tests answer with autoAnswers), paths.
%
% Functions
%   agentFolders - Extra folders searched for the agents' commands (AgentFolders).
%   parseAgents  - What the Agents option of agenticMATLAB_setup sets up.
%   savedMode    - "all" or "Cursor": the mode agenticMATLAB_setup last ran in.
%   savedPref    - A path saved by an earlier agenticMATLAB_setup run.
%
% Tests: tests/runAgentSetupTests.
