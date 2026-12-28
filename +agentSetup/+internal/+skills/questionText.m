function q = questionText(have, connected, incomplete)
% The question at the end of setup, for someone who may not know what skills are.
%   have        what is registered already (skills.registered)
%   connected   names of the agents that are set up; incomplete: found, but not set up fully
% q has title, done (what is finished), facts ([label, value] rows), about (what skills
% are, "" for someone who has chosen some), ask, note, short (for the log), yes and no.
arguments
    have (1,1) struct
    connected (1,:) string
    incomplete (1,:) string = strings(1, 0)
end
import agentSetup.internal.*
import agentSetup.internal.util.*
kits = toolkit.list();
products = [kits.product];
q = struct("title", "Register skills for your agents", ...
    "done", "Your toolkits are installed and connected to your agents.", ...
    "facts", ["Toolkits", strjoin(products, ", "); "Connected", strjoin(connected, ", ")], ...
    "about", "", "ask", "", "note", "", "short", "Register skills for all your projects now?", ...
    "yes", "Choose skills", "no", "Later");
if ~isempty(incomplete)
    q.facts(end+1, :) = ["Not complete", strjoin(incomplete, ", ") + " (see the Command Window)"];
end
if have.kind == "chosen"
    q.title = "Review the skills for your agents?";
    q.ask = sprintf("You already have %d skill group%s registered for all your projects on this computer. Review or change them now?", ...
        have.nGroups, plural(have.nGroups));
    q.short = "Review the skills for all your projects now?";
    q.yes = "Review skills";
    q.no = "Keep my skills";
    return
end
examples = {["writing tests", "analyzing data"], "building Simulink models", "reviewing Polyspace findings"};
examples = [examples{ismember(["MATLAB", "Simulink", "Polyspace"], products)}];
q.about = "Skills are instructions from MathWorks that show your agent how to do specific tasks well, such as " + ...
    listText(examples, "or") + ". Your agent already has the tools to use " + listText(products) + ...
    ". Skills help it get better results.";
q.ask = "Register the skills that fit your work now? They will be available in all your projects on this " + ...
    "computer (user level). You can change them at any time.";
if have.kind == "basic"
    q.note = "The basic " + listText(have.basicFor) + " skills are already registered.";
end
end
