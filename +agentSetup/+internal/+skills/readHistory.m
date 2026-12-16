function H = readHistory(file)
% Entries already in the "Change history" section of the skills list (newest first).
H = strings(0, 1);
if isfile(file)
    lines = splitlines(string(fileread(file)));
    k = find(lines == "## Change history", 1);
    if ~isempty(k)
        first = find(startsWith(lines(k+1:end), "### "), 1);
        if ~isempty(first), H = lines(k + first:end); end
    end
end
while ~isempty(H) && strtrim(H(end)) == ""
    H(end) = [];
end
end
