function printWarn(lines)
% Print one warning to the error stream, a "[WARN]" line for each of lines, and keep it
% for the list at the end of the run (logs.warnings).
arguments
    lines (1,:) string
end
fprintf(2, "  [WARN] %s\n", lines);
agentSetup.internal.logs.warnings("add", strjoin(strtrim(lines), " "));
end
