function txt = clean(txt)
% Command Window output as plain text: without colour codes, the backspaces MATLAB puts
% around warnings, and the steps of a progress line that was overwritten.
import agentSetup.internal.util.*
txt = replace(string(txt), sprintf("\r\n"), newline);
txt = regexprep(txt, "[\[\]{}]\x08", "");
txt = regexprep(txt, "[^\r\n]*\r(?=[^\n])", "");
txt = stripTerminalCodes(txt);
end
