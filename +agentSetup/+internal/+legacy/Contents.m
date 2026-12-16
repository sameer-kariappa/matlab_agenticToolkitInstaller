% Code for installations made before the current setup
%
% Everything in this folder deals with what older setups left on the computer:
%   - setupAgenticToolkit (agenticToolkitInstaller.mltbx) and the earlier
%     agent-driven setup: their folders, add-ons, MCP server and its agent entries,
%     skill links and unmarked skill copies (find/report/removePreviousInstall,
%     printPreviousInstallHelp), and old lines in startup.m (checkStartupFile).
%   - Older versions of these scripts: skill links into a skills-catalog and copies
%     marked .copied-by-setup (cleanUpOldSetup), copies marked
%     .matlab-customInstaller-managed (oldSkillMarker), and the old skills lists
%     claudeMatlabSkills.md / cursorMatlabSkills.md (mergeOldLists).
%
% To drop this support, delete this folder and the calls to legacy.* in
% setupMatlabAgents.m, registerMatlabSkills.m and chooseMatlabSkills.m (search for
% "legacy."), and tests/unit/LegacyTest.m.
