function out = warnings(action, txt)
% The warnings of the run in progress, repeated at its end (logs.printWarnings).
%   warnings()             the warnings so far, each with the step it came from
%   warnings("add", txt)   keep one (printWarn does this); the same one is kept once
%   warnings("step", txt)  what the run is doing now, for the warnings that follow
%   warnings("start"), warnings("stop")  used by logs.collectWarnings
% Outside a run nothing is kept.
arguments
    action (1,1) string {mustBeMember(action, ["list", "add", "step", "start", "stop", "running"])} = "list"
    txt (1,1) string = ""
end
persistent running step kept from
if isempty(running), running = false; step = ""; kept = strings(1, 0); from = strings(1, 0); end
switch action
    case {"start", "stop"}
        running = action == "start";
        step = "";
        kept = strings(1, 0);
        from = strings(1, 0);
    case "step"
        step = txt;
    case "add"
        if running && ~any(kept == txt)
            kept(end+1) = txt;
            from(end+1) = step;
        end
    case "running"
        out = running;
        return
end
out = kept;
out(from ~= "") = from(from ~= "") + ": " + kept(from ~= "");
end
