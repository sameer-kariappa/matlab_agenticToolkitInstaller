function [keys, source] = remembered(mode)
% The toolkits chosen last time, and where that was found:
%   "installer"  the MathWorks installer's state.yaml, so a choice made with the
%                installer itself counts too (see installer.recordIsCurrent)
%   "list"       the main skills list, chosenMatlabSkills.md
%   ""           nothing yet: MATLAB, and Simulink when it is installed. Polyspace only
%                when an older version of these scripts was told to include it.
arguments
    mode (1,1) string = agentSetup.internal.savedMode()
end
import agentSetup.internal.*
import agentSetup.internal.util.*
if installer.recordIsCurrent(mode)
    r = installer.registration("user");
    if r.found, keys = r.toolkits; source = "installer"; return; end
end
file = fullfile(homeFolder(), ".agents", "chosenMatlabSkills.md");
if isfile(file)
    line = regexp(string(fileread(file)), "(?m)^\*\*Toolkits:\*\*([^\r\n]*)", "tokens", "once");
    if ~isempty(line)
        found = lower(string(regexp(line(1), "MATK|SATK|PATK", "match")));
        if ~isempty(found), keys = toolkit.parse(found); source = "list"; return; end
    end
end
source = "";
keys = "matk";
if ~isempty(ver("simulink")), keys(end+1) = "satk"; end
if legacy.includedPolyspace(), keys(end+1) = "patk"; end
end
