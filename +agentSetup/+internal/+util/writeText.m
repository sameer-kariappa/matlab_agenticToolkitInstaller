function writeText(file, txt)
% Write txt to file as UTF-8, replacing what was there.
fid = fopen(file, "w", "n", "UTF-8");
if fid < 0, error("agenticMATLAB_setup:write", "Cannot write %s", file); end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, "%s", txt);
end
