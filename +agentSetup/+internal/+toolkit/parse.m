function keys = parse(values)
% The toolkits argument as keys, in a fixed order without repeats: "matk", "satk",
% "patk" (or "polyspace"), in any case, or "all" for the three of them.
import agentSetup.internal.*
known = ["matk", "satk", "patk"];
v = lower(strtrim(values));
v(v == "polyspace") = "patk";
if any(v == "all"), v = [v(v ~= "all"), known]; end
bad = find(~ismember(v, known), 1);
if ~isempty(bad)
    ours = agent.list();
    agents = lower([ours.Arg, ours.Aliases, "Claude", "Claude Code", "Codex", "Copilot", "GitHub Copilot", "OpenCode"]);
    hint = "";
    if any(v(bad) == agents)
        hint = " """ + values(bad) + """ is an agent: use Agents=""" + values(bad) + """.";
    end
    error("agenticMATLAB_setup:unknownToolkit", ...
        "Unknown toolkit ""%s"". Use ""matk"" (MATLAB), ""satk"" (Simulink), ""patk"" (Polyspace), several of them, or ""all"".%s", ...
        values(bad), hint);
end
keys = known(ismember(known, v));
end
