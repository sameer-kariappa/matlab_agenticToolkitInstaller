function [links, ok] = listLinks(folder)
% [path, target] of every link (symlink or junction, even a broken one) directly
% in folder, from ONE outside call. ok is false when the call itself failed.
links = strings(0, 2);
if ~isfolder(folder), ok = true; return; end
if ispc
    lit = replace(string(folder), "'", "''");
    cmd = "powershell -NoProfile -NonInteractive -Command ""Get-ChildItem -LiteralPath '" + lit + ...
        "' -Force -ErrorAction SilentlyContinue | Where-Object { $_.LinkType } | ForEach-Object { $_.FullName + [char]9 + ($_.Target -join ';') }""";
else
    % macOS / Linux: ask Java directly (no shell: zsh fails on globs that match nothing).
    ok = true;
    try
        files = java.io.File(char(folder)).listFiles();
        for k = 1:numel(files)
            jp = files(k).toPath();
            if java.nio.file.Files.isSymbolicLink(jp)
                links(end+1, :) = [string(files(k).getPath()), ...
                    string(java.nio.file.Files.readSymbolicLink(jp).toString())]; %#ok<AGROW>
            end
        end
    catch
        ok = false;
    end
    return
end
[st, out] = system(char(cmd));
ok = st == 0;
if ~ok, return; end
for ln = splitlines(strtrim(string(out))).'
    parts = split(ln, char(9));
    if numel(parts) == 2
        t = extractBefore(parts(2) + ";", ";");              % first target only
        t = regexprep(t, "^\\\\\?\?\\", "");                % junctions: drop the \??\ prefix
        links(end+1, :) = [parts(1), t]; %#ok<AGROW>
    end
end
end
