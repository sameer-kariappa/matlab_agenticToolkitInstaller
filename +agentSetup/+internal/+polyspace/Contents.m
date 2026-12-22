% The Polyspace Agentic Toolkit (toolkit "patk")
%
% The MathWorks installer downloads the Polyspace toolkit for everyone and never checks
% for Polyspace. These scripts set it up only when it is one of the chosen toolkits: the installer's
% configure in its agents (Claude Code, Codex, GitHub Copilot, OpenCode), syncServer and the skill
% copies in the others (agent.list).
%
% Functions
%   findInstall - Where Polyspace is installed, and which products.
%   included    - True when Polyspace is set up in this run.
%   products    - The Polyspace products, their commands and their skill groups.
%   report      - Prints what findInstall found, with a warning when Polyspace cannot work.
%   serverFile  - The Polyspace MCP server program.
%   syncServer  - Adds or removes the Polyspace MCP server in an agent set up here.
