function answer = askChoice(title, question, choices, default, echo)
% One question with 2 or 3 buttons: a dialog in the desktop, otherwise a prompt in
% the Command Window. Closing the dialog returns "". With echo (the default), the
% question and answer are printed in the Command Window. Tests queue the answers
% with autoAnswers instead.
arguments
    title (1,1) string
    question (1,1) string
    choices (1,:) string
    default (1,1) string
    echo (1,1) logical = true
end
import agentSetup.internal.util.*
queued = autoAnswers("next");          % tests queue their answers
if ~ismissing(queued)
    answer = queued;
elseif usejava("desktop")
    buttons = cellstr(choices);
    answer = string(questdlg(char(question), char(title), buttons{:}, char(default)));
else
    typed = strtrim(string(input(sprintf("  %s [%s, default %s]: ", replace(question, newline, " "), ...
        strjoin(choices, "/"), default), "s")));
    answer = default;
    if typed ~= ""
        hit = choices(startsWith(lower(choices), lower(typed)));
        answer = ternary(isempty(hit), "", hit(1));
    end
end
if ~echo, return; end
fprintf("  [ ?? ] %s -> %s\n", replace(question, newline, " "), ternary(answer == "", "(closed)", answer));
end
