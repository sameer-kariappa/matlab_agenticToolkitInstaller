function forgetToolkitPrefs()
% Remove the preferences that held the toolkits before they were part of the skills list.
for name = ["IncludePolyspace", "UseSimulink"]
    if ispref("MatlabAgenticToolkits", name), rmpref("MatlabAgenticToolkits", name); end
end
end
