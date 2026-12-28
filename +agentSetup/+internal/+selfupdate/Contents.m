% SELFUPDATE  Update these scripts from their latest release. Used by agenticMATLAB_selfUpdate.
%
%   offer            - What agenticMATLAB_setup does first: check, and ask when there is a newer version
%   installedVersion - The version of these scripts, and the files that belong to it
%   latestRelease    - The latest release on GitHub
%   download         - Download and unzip a release in a temporary folder, and check every file
%   readManifest     - Read the release.json that is in a release
%   getAsset         - Download one file of a release
%   isNewer          - Compare two version numbers
%   sha256           - Checksums of files
%   canAsk           - Whether there is someone to answer a question
%
% The files are replaced in agenticMATLAB_selfUpdate.m itself, not here: from the first
% replaced file on, calling any of these functions could run the new version's code.
%
% The release files are made by .github/scripts/build_release.py.
