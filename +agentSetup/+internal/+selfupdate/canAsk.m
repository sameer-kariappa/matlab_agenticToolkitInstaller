function tf = canAsk()
% Whether someone can answer a question: not with matlab -batch, unless a test queued answers.
tf = usejava("desktop") || ~batchStartupOptionUsed || agentSetup.internal.util.autoAnswers("waiting") == "yes";
end
