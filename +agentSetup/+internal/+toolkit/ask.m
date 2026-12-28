function keys = ask(ticked)
% Ask which toolkits to set up, in a window with the ticked ones preselected. Empty when
% cancelled. Without the MATLAB desktop this is an error: the choice has to be made in
% the call. Tests queue the answer with util.autoAnswers, for example "matk,satk".
import agentSetup.internal.*
import agentSetup.internal.util.*
keys = strings(1, 0);
queued = autoAnswers("next");
if ~ismissing(queued)
    if queued ~= "", keys = toolkit.parse(split(queued, ",").'); end
elseif usejava("desktop")
    fig = toolkit.window(ticked);
    uiwait(fig);
    if isvalid(fig)
        keys = fig.UserData;
        delete(fig);
    end
else
    error("agenticMATLAB_setup:noToolkits", ...
        "Say which toolkits to set up: agenticMATLAB_setup(""matk"") for MATLAB, ""satk"" for Simulink, " + ...
        """patk"" for Polyspace, several such as [""matk"",""satk""], or ""all"".");
end
end
