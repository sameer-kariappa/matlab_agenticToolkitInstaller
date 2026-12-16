function printStep(n, title)
% Print the heading of setup step n.
fprintf("\n---- Step %d: %s %s\n", n, title, repmat('-', 1, max(3, 62 - strlength(title))));
end
