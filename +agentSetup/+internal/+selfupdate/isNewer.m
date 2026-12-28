function tf = isNewer(a, b)
% Whether version a is newer than b: v0.5.0.1 is newer than v0.5.0, v0.10.0 than v0.9.0.
% The first three numbers are the MathWorks installer's version, a fourth is ours.
% Everything is newer than "" (unknown).
a = numbers(a);
b = numbers(b);
n = max(numel(a), numel(b));
a(end+1:n) = 0;
b(end+1:n) = 0;
k = find(a ~= b, 1);
tf = ~isempty(k) && a(k) > b(k);
end

function n = numbers(version)
n = double(string(regexp(version, "\d+", "match")));
n = reshape(n, 1, []);
end
