# Kung Food mobile

The Flutter app for iPhone and Android. Commands and rules: [README.md](README.md). Design, what is built, slices: [doc/plan.md](doc/plan.md).

**Before writing or reviewing Dart, read [doc/architecture.md](doc/architecture.md).** To deliver a slice, use the `app-slice` skill.

- Each repository holds only what is about it. A decision about the app is in [doc/decisions](doc/decisions/README.md) here. The server, the web app, their decisions and the glossary are in https://github.com/Kung-Food/kung-food.
- Epics are issues here. A slice marked **Server** in the plan is an issue and a pull request in `Kung-Food/kung-food`.
- Both repositories share one board: https://github.com/orgs/Kung-Food/projects/1.
- What is built is updated in `doc/plan.md`, in the pull request that builds it.
- AI proposes, people approve: AI output is saved only once a person accepts it.
- Test behaviour, each once, with the failing test first.
