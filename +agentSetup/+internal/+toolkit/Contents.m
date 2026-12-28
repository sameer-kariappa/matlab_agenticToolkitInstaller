% The toolkits to set up: MATLAB ("matk"), Simulink ("satk"), Polyspace ("patk")
%
% The choice is the toolkits argument of agenticMATLAB_setup, or its window. It is
% remembered as the MathWorks installer does it, see remembered.
%
% Functions
%   ask              - The window that asks which toolkits to set up.
%   chosen           - The toolkits of this run.
%   list             - Name, folder and GitHub repository of toolkits.
%   parse            - Checks the toolkits argument.
%   remembered       - The toolkits chosen last time, or the first-run choice.
%   syncMatlabServer - Adds, updates or removes the MATLAB MCP server in an agent set up here.
%   window           - Builds the window of ask.
