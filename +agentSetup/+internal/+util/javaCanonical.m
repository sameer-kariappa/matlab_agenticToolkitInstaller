function p = javaCanonical(p)
% Real path (symlinks in the folder path resolved), or the path itself.
try
    p = char(java.io.File(char(p)).getCanonicalPath());
catch
    p = char(p);
end
end
