function printBanner(title)
% Print a banner with title and the current date and time.
line = repmat('=', 1, 78);
fprintf("\n%s\n  %s\n  %s\n%s\n", line, title, char(datetime("now")), line);
end
