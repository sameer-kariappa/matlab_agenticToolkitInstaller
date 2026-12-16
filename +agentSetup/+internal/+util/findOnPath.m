function exe = findOnPath(name)
% First match for a command on the system PATH ("" if none).
if ispc
    [st, out] = system("where " + name + " 2>nul");
else
    [st, out] = system("command -v " + name + " 2>/dev/null");
end
exe = "";
if st == 0 && strtrim(string(out)) ~= ""
    lines = splitlines(strtrim(string(out)));
    exe = lines(1);
end
end
