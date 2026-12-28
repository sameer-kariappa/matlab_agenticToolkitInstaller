function reportPreviousInstall(found)
% Step 1: say what was found and what it means for the install in step 4.
import agentSetup.internal.util.*
if isempty(found)
    printOK("No previous installation (setupAgenticToolkit or agent-driven setup) found.");
    return
end
printNote("Found a previous installation of the toolkits (setupAgenticToolkit or the earlier agent-driven setup):");
for k = 1:size(found, 1)
    fprintf("      - %-38s %s\n", found(k, 1), found(k, 2));
end
printInfo("It must be removed before the toolkits are installed. After you confirm, setup removes");
printInfo("it: the old add-ons, the old folders, the old MCP server and its agent entries, and old");
printInfo("skill links. Unmarked copies of MathWorks skills are moved to skills-backup, not deleted.");
fprintf("\n");
end
