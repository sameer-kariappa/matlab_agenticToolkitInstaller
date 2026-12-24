function file = activeFile(newFile)
% The log file of the run in progress, "" when there is none. activeFile(file) sets it.
persistent saved
if isempty(saved), saved = ""; end
if nargin > 0, saved = string(newFile); end
file = saved;
end
