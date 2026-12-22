function tf = includedPolyspace()
% The IncludePolyspace option of v0.4.2 and earlier development versions, saved as a
% preference. Removed (forgetToolkitPrefs) once the toolkits are saved the current way.
tf = ispref("MatlabAgenticToolkits", "IncludePolyspace") && ...
    logical(getpref("MatlabAgenticToolkits", "IncludePolyspace"));
end
