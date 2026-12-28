function sums = sha256(files)
% The SHA-256 checksum of each file, in lower case; "" for a file that is not there.
% Uses Java, or the system's own command in a MATLAB without Java.
arguments
    files string
end
sums = strings(size(files));
for k = find(isfile(files(:))).'
    if usejava("jvm")
        sums(k) = withJava(files(k));
    else
        sums(k) = withCommand(files(k));
    end
end
end

function sum = withJava(file)
fid = fopen(file, "r");
bytes = fread(fid, Inf, "*uint8");
fclose(fid);
digest = java.security.MessageDigest.getInstance("SHA-256");
if ~isempty(bytes), digest.update(bytes); end
sum = lower(strjoin(string(dec2hex(typecast(digest.digest(), "uint8"), 2)), ""));
end

function sum = withCommand(file)
if ispc
    cmd = "certutil -hashfile """ + file + """ SHA256";
elseif ismac
    cmd = "shasum -a 256 " + agentSetup.internal.util.q(file);
else
    cmd = "sha256sum " + agentSetup.internal.util.q(file);
end
[~, out] = system(cmd);
sum = string(regexp(out, "\<[0-9a-fA-F]{64}\>", "match", "once"));
if ismissing(sum) || sum == ""
    error("agenticMATLAB_selfUpdate:noChecksum", "Could not compute the checksum of %s: %s", file, strtrim(out));
end
sum = lower(sum);
end
