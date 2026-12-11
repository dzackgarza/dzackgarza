# Architecture: GitHub profile repository

Inspected repository: `dzackgarza/dzackgarza`. Source revision: [`97d23d43262aee13a9ab155f485216b6f80d0d7d`](https://github.com/dzackgarza/dzackgarza/tree/97d23d43262aee13a9ab155f485216b6f80d0d7d). Inspection date: 2026-12-11.

Maintains a GitHub profile README and generates two SVG statistics cards from GitHub account and repository API responses. A scheduled or manual Actions workflow regenerates the cards and commits changed assets. The other executable surface is installed development scaffolding.

The statistics generator and workflow are repository-maintained. GitHub supplies account/repository information and profile rendering. Installed Spec Kit scripts/templates provide development tooling separately from the profile output.

This is a source-derived account of the implemented system. The source links are immutable. The model describes code structure and configured behavior; no application build, external service, or workload was executed for this documentation change.

## Navigation

- [Canonical LikeC4 model](docs/architecture/model.c4)
- [Generated diagrams and model navigation](docs/architecture/README.md)
- [Native JSON model](docs/architecture/model.json)
- [Tracked source ownership census](docs/architecture/source-files.csv)

## Entrypoints and composition

scripts/update_profile_stats.py runs main, which collects account/repository metadata and writes assets/github-stats.svg and assets/top-languages.svg. The Actions workflow invokes it on a weekly cron or workflow_dispatch. [scripts/update_profile_stats.py:main](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/scripts/update_profile_stats.py); [.github/workflows/profile-stats.yml](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.github/workflows/profile-stats.yml)

## Subsystems and responsibilities

| Model element | Responsibility and owned state | Implementation |
| --- | --- | --- |
| `project.collection` — GitHub metadata collection | Invokes gh api, paginates the account repository list, excludes forks from stars and language aggregation, and totals GitHub language byte counts across original repositories. | [scripts/update_profile_stats.py](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/scripts/update_profile_stats.py) |
| `project.cards` — SVG card rendering and output | Renders a common SVG shell with light/dark CSS; formats account statistics and the six largest language totals; escapes language labels and writes both selected asset paths. State: The two SVG files under assets are durable generated outputs committed by the workflow. | [scripts/update_profile_stats.py](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/scripts/update_profile_stats.py) |
| `project.refresh` — Scheduled regeneration and publication | Runs the generator with the Actions token, checks whether the two generated assets changed, and commits/pushes only those paths when they differ. | [.github/workflows/profile-stats.yml](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.github/workflows/profile-stats.yml) |
| `project.workflow` — Installed development workflow | Contains Spec Kit feature selection, prerequisite checks, template resolution, Markdown-section replacement and plan/task initialization scripts, with command templates and review-gated workflow configuration. These support development of this repository, rather than rendering the profile. | [.specify/scripts/bash/common.sh](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.specify/scripts/bash/common.sh); [.specify/scripts/bash/markdown_sections.py](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.specify/scripts/bash/markdown_sections.py); [.specify/workflows/speckit/workflow.yml](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.specify/workflows/speckit/workflow.yml) |
| `project.quality` — Shared quality-check adapter | Delegates commit/push/CI checks to the external docs-and-configs Just profile. | [justfile](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/justfile) |

## Concrete execution and data flows

### Refresh

Actions checks out the repository and executes the Python generator. collect queries GitHub through gh; main renders and writes two SVGs. The workflow exits without a commit if neither changed; otherwise it stages just those assets and pushes the refresh commit. [scripts/update_profile_stats.py:collect](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/scripts/update_profile_stats.py); [scripts/update_profile_stats.py:main](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/scripts/update_profile_stats.py); [.github/workflows/profile-stats.yml](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.github/workflows/profile-stats.yml)

## State, authorization, and process boundaries

The generator has no application service, request handler or database. Transient metadata resides in Python objects; the generated SVGs are its persistent outputs. GitHub CLI owns authentication and HTTP behavior, and the workflow provides GH_TOKEN through its environment. [scripts/update_profile_stats.py](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/scripts/update_profile_stats.py); [.github/workflows/profile-stats.yml](https://github.com/dzackgarza/dzackgarza/blob/97d23d43262aee13a9ab155f485216b6f80d0d7d/.github/workflows/profile-stats.yml)

## External dependencies

| Boundary | Responsibility outside the repository | Interface |
| --- | --- | --- |
| GitHub API and profile hosting | Returns account, repository and language data; hosts the Git repository and renders its profile README/assets. | gh api over HTTPS; Git |
| Shared ai-review-ci profile | Owns the actual docs-and-configs checks selected by the local recipes. | just -f external profile |

## Source coverage and exclusions

The inspected Git tree contains **40 tracked paths**. The CSV assigns **33 implementation, configuration, build, or test paths** to one primary model element each. Cross-cutting calls and shared state appear as relationships in the model. A primary owner is an indexing decision; it is not a claim that the file has only one responsibility. The census is a coverage check, not a claim that every source line was semantically read.

| Classification | Tracked paths |
| --- | ---: |
| build-configuration | 2 |
| excluded | 2 |
| generated-data | 5 |
| implementation | 1 |
| inherited-development-tooling | 30 |

### Explicit exclusions

| Tracked path or prefix group | Count | Reason |
| --- | ---: | --- |
| `CONTRIBUTING.md` | 1 | Repository prose, authored content, translation catalog, or asset; not executable architecture source |
| `README.md` | 1 | Repository prose, authored content, translation catalog, or asset; not executable architecture source |
| `assets/` | 5 | Profile image assets, including the two generated statistics cards. |

All tracked paths were classified before exclusions were counted. Generated source used by the implementation remains in the CSV with a generated role; authored corpora and generated data records are represented by their producer/consumer subsystem rather than expanded into diagram nodes.

## Regenerating the views

The canonical artifact is `docs/architecture/model.c4`. LikeC4 1.61.1 creates the checked-in Markdown/Mermaid and JSON exports. Run from the repository root with Node.js 22.23.3 or newer:

```sh
npx --yes likec4@1.61.1 validate --max-warnings 0 docs/architecture
npx --yes likec4@1.61.1 export markdown docs/architecture
npx --yes likec4@1.61.1 export json --pretty --skip-layout -o docs/architecture/model.json docs/architecture
```

When implementation changes, update semantic responsibilities, source links and relationship evidence first; then regenerate both native exports and the source ownership census.
