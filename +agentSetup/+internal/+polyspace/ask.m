function tf = ask(include, installerAgents)
% Apply the IncludePolyspace option and save it. Turning it on asks first, in a pop-up
% that says what Polyspace needs; once it is on, later runs do not ask again. Returns
% whether Polyspace is set up in this run. installerAgents: this run sets up the
% installer's agents, the only ones that get Polyspace.
import agentSetup.internal.*
import agentSetup.internal.util.*
tf = false;
if ~include
    if polyspace.saved(), polyspace.saved(false); end
    return
end
if ~installerAgents
    printWarn("Polyspace is not set up in this run: it is set up only in Claude Code, Codex and GitHub");
    printWarn("Copilot. Run setupMatlabAgents(IncludePolyspace=true), for all agents, to include it.");
    return
end
if ~polyspace.saved()
    names = [polyspace.products().name];
    question = "You chose to include Polyspace as well." + newline + newline + ...
        "Make sure Polyspace is installed on this computer: " + strjoin(names(1:end-1), ", ") + " or " + names(end) + ...
        ", R2025a or later. Without it, the Polyspace tools do not work in your agents.";
    if askChoice("Include Polyspace", question, ["Include Polyspace", "Skip Polyspace"], "Include Polyspace") ...
            ~= "Include Polyspace"
        printInfo("Polyspace skipped: only MATLAB and Simulink are set up.");
        return
    end
    polyspace.saved(true);
end
tf = true;
end
