function p = tidyPath(p)
% A path without surrounding spaces or a trailing separator, with "\" on Windows.
p = strtrim(string(p));
if ispc, p = replace(p, "/", "\"); end
p = regexprep(p, "(?<=.)[\\/]+$", "");    % no trailing separator (keeps a bare root)
end
