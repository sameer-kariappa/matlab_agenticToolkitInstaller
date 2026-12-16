function s = plural(n)
% "s" unless n is 1, to write "1 skill" and "2 skills".
import agentSetup.internal.util.ternary
s = ternary(n == 1, "", "s");
end
