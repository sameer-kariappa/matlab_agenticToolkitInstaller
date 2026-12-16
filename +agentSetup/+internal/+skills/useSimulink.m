function tf = useSimulink()
% Whether setup set up Simulink (saved by setupMatlabAgents), else whether it is installed.
if ispref("MatlabAgenticToolkits", "UseSimulink")
    tf = logical(getpref("MatlabAgenticToolkits", "UseSimulink"));
else
    tf = ~isempty(ver("simulink"));
end
end
