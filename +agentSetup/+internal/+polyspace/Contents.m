% The opt-in Polyspace Agentic Toolkit (the IncludePolyspace option)
%
% The MathWorks installer downloads the Polyspace toolkit for everyone and never checks
% for Polyspace. These scripts set it up only when the user asks for it, in the agents
% the installer configures (Claude Code, Codex, GitHub Copilot).
%
% Functions
%   ask         - The pop-up when Polyspace is turned on; saves the choice.
%   findInstall - Where Polyspace is installed, and which products.
%   included    - True when Polyspace is set up together with MATLAB and Simulink.
%   products    - The Polyspace products, their commands and their skill groups.
%   report      - Prints what findInstall found, with a warning when Polyspace cannot work.
%   saved       - The saved IncludePolyspace choice.
