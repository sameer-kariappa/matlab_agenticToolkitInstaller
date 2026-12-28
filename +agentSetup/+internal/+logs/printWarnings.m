function printWarnings()
% Repeat the warnings of this run, so they are not lost in the output above.
import agentSetup.internal.*
all_ = logs.warnings();
if isempty(all_)
    fprintf("\n  No warnings.\n");
    return
end
fprintf(2, "\n  Warnings (%d)\n", numel(all_));
for k = 1:numel(all_)
    lines = splitlines(string(textwrap(cellstr(all_(k)), 88)));
    fprintf(2, "  %2d. %s\n", k, strjoin(lines, newline + "      "));
end
end
