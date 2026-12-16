function c = deleteMember(c, s, e)
% Delete the object member c(s:e) ("name": {...}) and the comma that separates it
% from its neighbour, keeping the layout of the rest.
p = s - 1;
while p >= 1 && isspace(c(p)), p = p - 1; end      % c(p) is "{" or ","
a = e + 1;
while a <= numel(c) && isspace(c(a)), a = a + 1; end
if a <= numel(c) && c(a) == ','                      % not the last member
    c(p+1:a) = [];
elseif c(p) == ','                                    % last member: drop the comma before it
    c(p:e) = [];
else                                                  % the only member
    c(p+1:e) = [];
end
end
