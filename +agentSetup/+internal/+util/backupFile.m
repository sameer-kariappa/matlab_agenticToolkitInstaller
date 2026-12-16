function backup = backupFile(file)
% Copy file to <file>.bak_<yyyyMMdd_HHmmss> next to it, and return that path.
backup = string(file) + ".bak_" + string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
copyfile(file, backup);
end
