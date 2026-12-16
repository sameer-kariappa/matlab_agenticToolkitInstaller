function v = savedPref(name)
% A path saved by an earlier setup run (new group name first, then the old one).
v = "";
for group = ["MatlabAgenticToolkits", "ClaudeAgenticToolkits"]
    if ispref(group, name)
        v = string(getpref(group, name));
        return
    end
end
end
