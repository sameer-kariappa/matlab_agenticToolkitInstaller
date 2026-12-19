function tf = saved(newValue)
% The IncludePolyspace option of setupMatlabAgents and registerMatlabSkills, saved in
% the MatlabAgenticToolkits pref so that later runs keep it. saved(tf) sets it.
if nargin > 0, setpref("MatlabAgenticToolkits", "IncludePolyspace", logical(newValue)); end
tf = ispref("MatlabAgenticToolkits", "IncludePolyspace") && ...
    logical(getpref("MatlabAgenticToolkits", "IncludePolyspace"));
end
