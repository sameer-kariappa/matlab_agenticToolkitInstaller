function varargout = registerMatlabSkills(opts)
%REGISTERMATLABSKILLS  Old name of agenticMATLAB_registerSkills. Will be removed in a later version.
%
%   The options have the same names, except IncludePolyspace: use Toolkits instead.
%
%   See also AGENTICMATLAB_REGISTERSKILLS.

arguments
    opts.Scope
    opts.ProjectFolder
    opts.Choose
    opts.Source
    opts.ReplaceSkillCopies
    opts.ShowBanner
    opts.AgentFolders
    opts.IncludePolyspace (1,1) logical
end
import agentSetup.internal.*
fprintf("registerMatlabSkills is now called agenticMATLAB_registerSkills. The old name still works, but will be removed.\n");
if isfield(opts, "IncludePolyspace")
    opts.Toolkits = setdiff(toolkit.remembered(), "patk");
    if opts.IncludePolyspace, opts.Toolkits(end+1) = "patk"; end
    opts = rmfield(opts, "IncludePolyspace");
end
args = namedargs2cell(opts);
[varargout{1:nargout}] = agenticMATLAB_registerSkills(args{:});
end
