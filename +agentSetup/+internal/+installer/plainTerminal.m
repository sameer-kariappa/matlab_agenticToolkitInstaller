function restore = plainTerminal()
% Run the installer without terminal questions, until the returned object is cleared.
% The installer asks the terminal for its background colour. MATLAB's system gives it a
% terminal that never answers, so every call, even "version", waited 4 seconds. It does
% not ask a terminal of type "dumb"; its output is otherwise the same.
old = string(getenv("TERM"));
setenv("TERM", "dumb");
restore = onCleanup(@() setenv("TERM", old));
end
