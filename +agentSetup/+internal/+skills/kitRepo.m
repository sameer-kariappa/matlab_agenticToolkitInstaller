function repo = kitRepo(kit)
% The toolkit folder of a kit: "MATK", "SATK" or "PATK".
repos = dictionary(["MATK", "SATK", "PATK"], ...
    ["matlab-agentic-toolkit", "simulink-agentic-toolkit", "polyspace-agentic-toolkit"]);
repo = repos(kit);
end
