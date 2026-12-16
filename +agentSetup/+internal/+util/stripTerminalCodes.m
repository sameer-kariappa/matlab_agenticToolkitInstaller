function out = stripTerminalCodes(out)
% Command-line tools run from MATLAB may format their output for a terminal: cursor
% moves ("ESC[<n>G") instead of spaces, plus colour and cursor codes. Turn the
% moves back into spaces and drop the rest.
out = regexprep(string(out), "\x1B\[\d*G", " ");
out = regexprep(out, "\x1B(\[[0-9;?]*[A-Za-z]|[78()][A-Za-z0-9]?)", "");
out = replace(out, char(13), "");
end
