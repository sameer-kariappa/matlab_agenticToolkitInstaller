function yes = askNow(q)
% Ask q (from skills.questionText) in a window. Without the MATLAB desktop there is no
% window to choose the skills in either, so this does not ask: false. Tests queue the
% answer (q.yes or q.no) with util.autoAnswers.
import agentSetup.internal.*
import agentSetup.internal.util.*
yes = false;
queued = autoAnswers("next");
if ~ismissing(queued)
    answer = queued;
elseif usejava("desktop")
    fig = skills.questionWindow(q);
    uiwait(fig);
    answer = q.no;
    if isvalid(fig)
        answer = string(fig.UserData);
        delete(fig);
    end
else
    return
end
yes = answer == q.yes;
fprintf("  [ ?? ] %s -> %s\n", q.short, ternary(yes, q.yes, q.no));
end
