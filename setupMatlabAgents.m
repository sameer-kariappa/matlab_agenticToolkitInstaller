function varargout = setupMatlabAgents(agents, opts)
%SETUPMATLABAGENTS  Old name of agenticMATLAB_setup. Will be removed in a later version.
%
%   setupMatlabAgents()          is now  agenticMATLAB_setup
%   setupMatlabAgents("Cursor")  is now  agenticMATLAB_setup(toolkits, Agents="Cursor")
%   The other options have the same names.
%
%   See also AGENTICMATLAB_SETUP.

arguments
    agents (1,:) string = strings(1, 0)
    opts.MatlabRoot
    opts.InstallerPath
    opts.SkipInstall
    opts.ReplaceSkillCopies
    opts.FixStartup
    opts.DisableTelemetry
    opts.AskRegisterSkills
    opts.AgentFolders
    opts.IncludePolyspace (1,1) logical
end
fprintf("setupMatlabAgents is now called agenticMATLAB_setup. The old name still works, but will be removed.\n");
toolkits = strings(1, 0);              % not given: agenticMATLAB_setup asks
if isfield(opts, "IncludePolyspace")
    toolkits = ["matk", "satk"];
    if opts.IncludePolyspace, toolkits = "all"; end
    opts = rmfield(opts, "IncludePolyspace");
end
if ~isempty(agents), opts.Agents = agents; end
args = namedargs2cell(opts);
[varargout{1:nargout}] = agenticMATLAB_setup(toolkits, args{:});
end
