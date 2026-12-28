function getAsset(version, name, file, timeout)
% Download the file called name of a release of these scripts to file. version is a tag
% such as "v0.5.0", or "latest". These links do not use up GitHub's hourly API limit.
% Tests set AGENTICMATLAB_TEST_RELEASES to a folder with <version>/<name> instead.
arguments
    version (1,1) string
    name (1,1) string
    file (1,1) string
    timeout (1,1) double = 60
end
testFolder = string(getenv("AGENTICMATLAB_TEST_RELEASES"));
if testFolder ~= ""
    copyfile(fullfile(testFolder, version, name), file);
    return
end
repo = "https://github.com/sameer-kariappa/matlab_agenticToolkitInstaller/releases/";
where = "download/" + version;
if version == "latest", where = "latest/download"; end
websave(file, repo + where + "/" + name, weboptions(Timeout=timeout));
end
