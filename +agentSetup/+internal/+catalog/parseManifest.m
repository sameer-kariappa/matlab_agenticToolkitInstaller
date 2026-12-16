function groups = parseManifest(txt)
% Minimal reader for the skill-groups list in manifest.yaml:
%   - name: matlab-core / display-name: "..." / required: true
groups = struct("name", {}, "display", {}, "required", {});
lines = splitlines(string(txt));
inGroups = false;
isDuplicate = false;                   % true while reading a repeated "- name:" entry
for k = 1:numel(lines)
    ln = lines(k);
    if startsWith(ln, "skill-groups:"), inGroups = true; continue; end
    if inGroups && strlength(ln) > 0 && ~startsWith(ln, [" ", "#", "-"]), break; end   % next top-level key
    if ~inGroups, continue; end
    t = regexp(ln, "^\s*-\s*name:\s*(\S+)", "tokens", "once");
    if ~isempty(t)
        name = strip(string(t{1}), """");
        isDuplicate = ~isempty(groups) && any([groups.name] == name);
        if ~isDuplicate
            groups(end+1) = struct("name", name, "display", "", "required", false); %#ok<AGROW>
        end
        continue
    end
    if isempty(groups) || isDuplicate, continue; end
    t = regexp(ln, "^\s+display-name:\s*""?([^""]*)""?", "tokens", "once");
    if ~isempty(t), groups(end).display = string(t{1}); end
    if ~isempty(regexp(ln, "^\s+required:\s*true", "once")), groups(end).required = true; end
end
end
