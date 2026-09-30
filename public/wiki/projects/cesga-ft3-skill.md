---
title: cesga-ft3-skill
related:
  - "[always-typst.skill](always-typst.skill.md)"
  - "[malpp](malpp.md)"
  - "[isf](isf.md)"
categories:
  - Claude skills
---

**cesga-ft3** is a [Claude skill](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview)
for CESGA's FinisTerrae III supercomputer: access, hardware, storage and
modules, writing Slurm job scripts, and interactive work. Claude only reads
on the cluster and gives you the commands to run yourself.

Claude picks it up automatically when you mention FT3, CESGA, `sbatch`, Slurm
jobs and similar.

## Contents

```
cesga-ft3/
├── SKILL.md                  # key facts, access rule, job script basics, caveats
└── references/
    ├── ft3-guide.md          # condensed official FT3 user guide
    └── sbatch-guide.md       # directives, MPI launch, templates, checklist
```

## Installation

Download `cesga-ft3.zip` from the
[latest release](https://github.com/hugoocoto/cesga-ft3-skill/releases/latest/download/cesga-ft3.zip).

- **Claude (web or desktop):** enable code execution in Settings →
  Capabilities, then upload the zip in Skills.
- **Claude Code:**

```
$ curl -L -o /tmp/cesga-ft3.zip \
  https://github.com/hugoocoto/cesga-ft3-skill/releases/latest/download/cesga-ft3.zip
$ mkdir -p ~/.claude/skills
$ unzip -o /tmp/cesga-ft3.zip -d ~/.claude/skills/
```

Every push that touches the skill publishes a new release.

> [!NOTE]
> Limits, partitions and module versions were captured in September 2026 and
> change over time. Confirm on the machine (`batchlim`, `sinfo`,
> `module spider`) when an exact number matters.

## See also

- [Source code](https://github.com/hugoocoto/cesga-ft3-skill)
