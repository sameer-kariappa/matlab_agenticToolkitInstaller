# Register Skills

[Back to the README](../README.md)

- [Register the Skills](#register-the-skills)
- [Choose Skill Groups for All Projects](#choose-skill-groups-for-all-projects)
- [Choose Skill Groups for One Project](#choose-skill-groups-for-one-project)
- [Where Skills Go](#where-skills-go)

## Register the Skills

Skills are instructions from MathWorks that show your agent how to do specific tasks well, such as writing tests or
building Simulink models. Your agent can use MATLAB and Simulink without them, but skills help it get better results.

`agenticMATLAB_setup` registers the required skill groups of your toolkits, and any groups you chose before, for every
agent it finds. At the end, it asks whether to choose the skills that fit your work now:

<img src="registerSkillsQuestion.png" alt="Window at the end of setup that explains what skills are, with the buttons Later and Choose skills" width="560">

- **Choose skills** opens the window described in
  [Choose Skill Groups for All Projects](#choose-skill-groups-for-all-projects).
- **Later** leaves your skills as they are. If you have no skills yet, or only the required ones, setup ends with a
  reminder to run `agenticMATLAB_registerSkills`.

If you chose skill groups before, the window asks whether to review them instead, with the buttons **Keep my skills**
and **Review skills**. These skills are at user level: they apply to all projects on this computer.

To change your skill groups at any time, run `agenticMATLAB_registerSkills`. Run it from the folder where you
extracted this repository, or add that folder to the MATLAB path first (see
[Update These Scripts](Update-and-Uninstall.md#update-these-scripts)).

```matlab
agenticMATLAB_registerSkills
```

It first asks where to register the skills:

- **User level**: all projects you work on on this computer. See
  [Choose Skill Groups for All Projects](#choose-skill-groups-for-all-projects).
- **Project level**: only the project in the current MATLAB folder, which the window shows. See
  [Choose Skill Groups for One Project](#choose-skill-groups-for-one-project).

To choose groups without any window, name them. For example, in a script:

```matlab
agenticMATLAB_registerSkills(Scope="user",SkillGroups=["matlab-core","signal-processing"])
```

To skip only the first question, run `agenticMATLAB_registerSkills(Scope="user")` or `agenticMATLAB_registerSkills(Scope="project")`.

The window lists the groups of the toolkits you chose in `agenticMATLAB_setup`, and opens with the groups you chose
last time, also when you chose them with the Agentic Toolkit Installer. See
[How Your Choices Are Remembered](Reference.md#how-your-choices-are-remembered).

`agenticMATLAB_registerSkills` works with the toolkits installed on this computer and does not check for updates. To
update the toolkits, run `agenticMATLAB_setup`. It sets up the skills for every agent that is installed on this
computer. If you install an agent later, run it again.

## Choose Skill Groups for All Projects

In the window that opens, select the skill groups to enable at **user scope**, which makes them available in
all projects, then click **Register these skills**. If you are not sure where to start with MATLAB, select `matlab-core`. `agenticMATLAB_registerSkills` sets up the chosen groups, plus the
required groups, for every agent. To change your choices later, run `agenticMATLAB_registerSkills` again.

As in the Agentic Toolkit Installer, the groups a toolkit marks as required are always set up and cannot be cleared
in the window: `model-based-design-core` for Simulink, and `polyspace-core` and `polyspace-static-core` for
Polyspace. The MATLAB toolkit has none: MATLAB Core (`matlab-core`) is an ordinary choice.

Some group names, such as `control-systems` and `signal-processing`, are in both the MATLAB and the Simulink toolkit.
When you set up both toolkits, these are ticked together, because the installer's `configure` turns on a group name in
every toolkit that has it.

<img src="registerSkillsApp.png" alt="Skill group selection window opened by agenticMATLAB_registerSkills" width="700">

The window lists the skill groups in one scrolling list, with a heading for each toolkit and the skills in each
group. It also shows the installed version of each toolkit.

Enable only the skill groups relevant to your work. Agents trigger the right skills more reliably when fewer
skills are loaded. For details about each skill group, see the skills catalogs for the
[MATLAB](https://github.com/matlab/matlab-agentic-toolkit/tree/main/skills-catalog),
[Simulink](https://github.com/matlab/simulink-agentic-toolkit/tree/main/skills-catalog), and
[Polyspace](https://github.com/mathworks/polyspace-agentic-toolkit/tree/main/skills-catalog) toolkits.

## Choose Skill Groups for One Project

To enable additional skill groups for one project only, navigate to the project folder, run
`agenticMATLAB_registerSkills`, and choose **Project level**. Or run these commands:

```matlab
cd <project folder>
agenticMATLAB_registerSkills(Scope="project")
```

This enables the additional skill groups at **project scope**, on top of your user-scope skill groups. The
skills are copied into the project's skills folders (see [Where Skills Go](#where-skills-go)). If the project
uses Git, consider adding those folders to `.gitignore`: they are replaced on every run.

As the Agentic Toolkit Installer does, the project's skills folders get the required groups
of your toolkits plus the project's own extra groups, even though the required groups are also set up for all
projects. Cursor's, Grok Build's, and Devin's project folders get the same set.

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
itself, and `agenticMATLAB_registerSkills` stops copying skills for Cursor. You do not need to clean anything up. The
Grok Build and Devin copies are made the same way.

Grok Build also loads skills from `~/.claude/skills`, `~/.cursor/skills`, and `~/.agents/skills`, but it loads
each skill name only once, so the skills do not appear twice. OpenCode also loads `~/.claude/skills` and
`~/.agents/skills`, and it too keeps one copy of each skill.

Devin also loads skills from Claude Code's, Cursor's, Codex's, and GitHub Copilot's skills folders, and lists
each copy, so the skills can appear more than once. To turn that off, see
[Devin](Agents-and-MCP.md#skills-that-appear-more-than-once).

Every time `agenticMATLAB_setup` or `agenticMATLAB_registerSkills` runs, the skill folders that carry the marker file are
deleted and copied again from the installed toolkits, with your current skill groups. That is how toolkit
updates, new skills, and groups you turn off take effect, the same way the Agentic Toolkit Installer does it. So:

- Do not edit these copies: your changes are lost on the next run.
- Skill folders without a marker file, such as your own skills, are never changed.
