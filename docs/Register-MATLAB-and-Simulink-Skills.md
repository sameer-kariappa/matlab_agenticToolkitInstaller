# Register MATLAB and Simulink Skills

[Back to the README](../README.md)

- [Register the Skills](#register-the-skills)
- [Choose Skill Groups for All Projects](#choose-skill-groups-for-all-projects)
- [Choose Skill Groups for One Project](#choose-skill-groups-for-one-project)
- [Where Skills Go](#where-skills-go)

## Register the Skills

`setupMatlabAgents` registers the skills for you as part of the initial setup: it sets up your saved skill
groups for every agent it finds and, at the end, asks whether to register your user-level skills now. User-level
skills apply to all projects you work on on this computer.

To change your skill groups at any time, run `registerMatlabSkills`. Run it from the folder where you
extracted this repository, or add that folder to the MATLAB path first (see
[Update These Scripts](Update-and-Uninstall.md#update-these-scripts)).

```matlab
registerMatlabSkills
```

It first asks where to register the skills:

- **User level**: all projects you work on on this computer. See
  [Choose Skill Groups for All Projects](#choose-skill-groups-for-all-projects).
- **Project level**: only the project in the current MATLAB folder, which the window shows. See
  [Choose Skill Groups for One Project](#choose-skill-groups-for-one-project).

To skip this question, run `registerMatlabSkills(Scope="user")` or `registerMatlabSkills(Scope="project")`.

`registerMatlabSkills` works with the toolkits installed on this computer and does not check for updates. To
update the toolkits, run `setupMatlabAgents`. It sets up the skills for every agent that is installed on this
computer. If you install an agent later, run it again.

## Choose Skill Groups for All Projects

In the window that opens, select the skill groups to enable at **user scope**, which makes them available in
all projects, then click **Register these skills**. `registerMatlabSkills` sets up the chosen groups, plus the
required groups, for every agent. To change your choices later, run `registerMatlabSkills` again.

As in the Agentic Toolkit Installer, only the groups a toolkit marks as required are always set up and cannot
be cleared in the window: Model-Based Design Core (`model-based-design-core`), when Simulink is installed.
MATLAB Core (`matlab-core`) is an ordinary choice. If it was set up before, it stays chosen.

Without Simulink, choose at least one skill group. When no group is chosen at all, `registerMatlabSkills`
does not run the installer's `configure`, because `configure` would add the Model-Based Design Core skills
anyway. Claude Code, Codex, GitHub Copilot, and OpenCode then keep their current skills and MATLAB MCP server entry; on a
first setup, they get neither until you choose a group.

<img src="registerSkillsApp.png" alt="Skill group selection window opened by registerMatlabSkills" width="700">

The window lists the skill groups of both toolkits in one scrolling list, with a heading for each toolkit and the
skills in each group. It also shows the installed version of each toolkit. If you included
[Polyspace](Agents-and-MCP.md#polyspace), its skill groups are listed too.

Enable only the skill groups relevant to your work. Agents trigger the right skills more reliably when fewer
skills are loaded. For details about each skill group, see the skills catalogs for the
[MATLAB Agentic Toolkit](https://github.com/matlab/matlab-agentic-toolkit/tree/main/skills-catalog) and the
[Simulink Agentic Toolkit](https://github.com/matlab/simulink-agentic-toolkit/tree/main/skills-catalog).

## Choose Skill Groups for One Project

To enable additional skill groups for one project only, navigate to the project folder, run
`registerMatlabSkills`, and choose **Project level**. Or run these commands:

```matlab
cd <project folder>
registerMatlabSkills(Scope="project")
```

This enables the additional skill groups at **project scope**, on top of your user-scope skill groups. The
skills are copied into the project's skills folders (see [Where Skills Go](#where-skills-go)). If the project
uses Git, consider adding those folders to `.gitignore`: they are replaced on every run.

As the Agentic Toolkit Installer does, the project's skills folders get the required group
(`model-based-design-core`, when Simulink is installed) plus the project's own extra groups, even though the
required group is also set up for all projects. Cursor's, Grok Build's, and Devin's project folders get the same set.

## Where Skills Go

Skills are copied into each agent's own skills folder. Links are not used, and nothing is put in the shared
`~/.agents/skills` folder. Copies work on every computer, including offline (air-gapped) computers, need no
symbolic-link permissions, and each agent loads each skill only once.

| Agent | All projects | One project | Set up by | Marker file in each skill |
|---|---|---|---|---|
| Claude Code | `~/.claude/skills` | `<project>/.claude/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| Codex | `~/.codex/skills` | `<project>/.codex/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| GitHub Copilot | `~/.copilot/skills` | `<project>/.github/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| OpenCode (v2: CLI or desktop app) | `~/.config/opencode/skills` | `<project>/.opencode/skills` | Agentic Toolkit Installer | `.mathworks-managed` |
| Cursor | `~/.cursor/skills` | `<project>/.cursor/skills` | This repository, until the installer supports Cursor | `.mathworks-managed` |
| Grok Build CLI | `~/.grok/skills` | `<project>/.grok/skills` | This repository, until the installer supports Grok Build | `.mathworks-managed` |
| Devin CLI and Devin Desktop | `~/.config/devin/skills` (Windows: `%APPDATA%\devin\skills`) | `<project>/.devin/skills` | This repository, until the installer supports Devin | `.mathworks-managed` |

The Cursor copies are made exactly as the Agentic Toolkit Installer makes its own: the same folders and the same
empty `.mathworks-managed` marker file. When the installer supports Cursor, its `configure` replaces these copies
itself, and `registerMatlabSkills` stops copying skills for Cursor. You do not need to clean anything up. The
Grok Build and Devin copies are made the same way.

Grok Build also loads skills from `~/.claude/skills`, `~/.cursor/skills`, and `~/.agents/skills`, but it loads
each skill name only once, so the skills do not appear twice. OpenCode also loads `~/.claude/skills` and
`~/.agents/skills`, and it too keeps one copy of each skill.

Devin also loads skills from Claude Code's, Cursor's, Codex's, and GitHub Copilot's skills folders, and lists
each copy, so the skills can appear more than once. To turn that off, see
[Devin](Agents-and-MCP.md#skills-that-appear-more-than-once).

Every time `setupMatlabAgents` or `registerMatlabSkills` runs, the skill folders that carry the marker file are
deleted and copied again from the installed toolkits, with your current skill groups. That is how toolkit
updates, new skills, and groups you turn off take effect, the same way the Agentic Toolkit Installer does it. So:

- Do not edit these copies: your changes are lost on the next run.
- Skill folders without a marker file, such as your own skills, are never changed.
