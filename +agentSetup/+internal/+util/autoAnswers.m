function answer = autoAnswers(action, answers)
% Test hook for askChoice. autoAnswers("set", answers) queues answers; askChoice
% then takes the next one (autoAnswers("next")) instead of asking, until the queue
% is empty. autoAnswers("set", strings(1, 0)) empties it. Returns <missing> when
% the queue is empty. autoAnswers("waiting") is "yes" when there are answers left.
arguments
    action (1,1) string {mustBeMember(action, ["set", "next", "waiting"])}
    answers (1,:) string = strings(1, 0)
end
persistent queue
if isempty(queue), queue = strings(1, 0); end
answer = string(missing);
if action == "set"
    queue = answers;
elseif action == "waiting"
    answer = "no";
    if ~isempty(queue), answer = "yes"; end
elseif ~isempty(queue)
    answer = queue(1);
    queue(1) = [];
end
end
