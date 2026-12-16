function repo = kitRepo(kit)
% The toolkit folder of a kit: "MATK" or "SATK".
import agentSetup.internal.util.*
repo = ternary(kit == "MATK", "matlab-agentic-toolkit", "simulink-agentic-toolkit");
end
