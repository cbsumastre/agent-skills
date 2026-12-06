<!--
PUBLISHING NOTES (do not copy into Medium)
- Paste from the "# A development environment..." line onward. Title and subtitle go in their own fields.
- Medium has no tables and no H3: the table became a list and sub-sections are bold.
- Tags (max 5): Artificial Intelligence, Software Development, Docker, Developer Tools, Productivity
- For code blocks, paste the text and type ``` on a new line, or use the code icon.
- If you also publish the Spanish version, link the two at the end.
-->

# A development environment needs instructions too: how configurar-entorno-desarrollo works

## Devcontainers, coding agents, services and shared conventions: a skill so you stop re-explaining how every project starts.

Starting a project isn't just about generating an application.

Before writing the first feature, you have to decide where the code will run, which tools the team needs, how the database will start, and which instructions the AI agents will follow.

We can do it by hand. We can copy the setup from the previous project. Or we can ask an agent and trust it to remember all our preferences.

The problem with that last option is that, without a shared procedure, every conversation can produce a different environment.

The [configurar-entorno-desarrollo](https://github.com/cbsumastre/agent-skills/tree/main/skills/configurar-entorno-desarrollo) skill tries to solve exactly that: **turn a way of setting up and maintaining projects into reusable instructions for coding agents**.

It doesn't generate the application, and it doesn't try to replace each framework's own tooling. Its job is to prepare the place where you will build it.

Note: the skill's name and its instructions are written in Spanish. The ideas translate to any language, but that's what you'll see in the repository.

## What a skill is, and why a prompt isn't enough

A skill that follows the [Agent Skills](https://agentskills.io) standard is a folder containing instructions and, when needed, references, scripts and templates.

Here, the structure separates four responsibilities:

```
configurar-entorno-desarrollo/
├── SKILL.md
├── references/
├── scripts/
└── assets/
```

- **SKILL.md** explains when to step in and which procedure to follow.
- **references/** holds the specific guides for stacks, agents and services.
- **scripts/** handles concrete tasks, such as looking up versions.
- **assets/** provides the environment templates.

The difference from a long prompt isn't just that the text is saved. It's that you **organize knowledge and combine instructions with executable pieces**.

The agent interprets the project and adapts the files. Scripts and templates keep it from improvising every detail.

This also sets it apart from a traditional generator: a skill is more flexible, but its result still depends on how the agent interprets and executes the instructions.

## Three modes for three moments in a project

The name matters: configurar-entorno-desarrollo ("configure development environment") isn't limited to day one.

It has three working modes:

- **New** — There is no .devcontainer/. Goal: set up the initial environment.
- **Adjust** — The environment already exists. Goal: modify it while respecting customizations.
- **GitHub** — The repository is about to be shared or published. Goal: review its readiness and protection measures.

This split avoids treating a project with months of work as if it were an empty folder.

**New: prepare first, generate later**

In a new project, the skill collects the missing decisions: stack, agents, services, MCPs, extensions and preferences.

Questions are grouped into a single message and come with defaults where it makes sense. The goal is to reduce interruptions, not to replace the user's decisions.

With those answers it prepares a structure like this:

```
.devcontainer/
├── docker-compose.yaml
├── Dockerfile
├── devcontainer.json
└── post-create.sh

AGENTS.md
.gitignore
tmp/
```

Agent-specific files and the chosen integrations are added on top.

One decision is especially useful: **the application code is generated afterwards, inside the container**.

That way, the host machine doesn't need every project's runtimes installed. The environment provides the tools, and then you use the framework's usual generator.

If code already exists, the skill must respect it and infer the stack from its manifests.

**Adjust: change without regenerating**

Adjust mode starts by reading what exists.

It reviews the devcontainer, services, instructions and agent configuration. From that inventory it proposes changes and applies the accepted ones through minimal edits.

For example:

> Add Redis to the devcontainer and keep the rest of the configuration.

That shouldn't mean replacing the Compose file with a fresh template. It means adding the service and keeping its variables, connections and instructions consistent.

The core rule is simple:

> What the agent doesn't recognize may be a user customization, not a mistake to fix.

It also tells maintenance updates apart from more delicate changes. Updating a tool doesn't carry the same risk as bumping PostgreSQL to a new major version and having to migrate its data.

**GitHub: preparing is not publishing automatically**

The third mode covers a moment that often falls outside the initial setup: sharing the repository.

It includes a review of things like:

- Secrets in files and in history.
- Main branch protection.
- Secrets used by workflows.
- GitHub Actions permissions.
- Vulnerable-dependency alerts.
- License and contribution docs.

Its role is to advise and to apply what the user confirms, checking what their GitHub plan allows.

**It doesn't commit or push.** Secret values shouldn't go through the chat either: the user enters them through the proper tools.

This review helps avoid oversights, but it shouldn't be mistaken for an exhaustive security audit.

## Why it uses Compose even without a database

One of its most distinctive decisions is to use Docker Compose even when the only thing running is the development container.

It may look like an unnecessary layer. But it keeps a stable structure from the start.

If we later need PostgreSQL or Redis, we add services to the same file instead of changing how the environment starts.

Inside the Compose network, services are reached by name:

```
postgres:5432
redis:6379
```

This avoids a common confusion: inside the development container, localhost is neither the PostgreSQL container nor the host machine.

By default, services don't publish their ports directly. When you need access from the host, the configuration relies on VS Code port forwarding.

## Agents inside the container, without unlimited access to the host

The skill offers Claude Code and opencode as defaults, and lets you pick other agents or remove the ones you don't need.

Running them inside the environment puts their tools closer to the project's, but we shouldn't overstate what that means.

**A devcontainer doesn't automatically turn the agent into a fully isolated process.** The code is mounted inside the container, and credentials or network connections may be available.

That's why it matters that the configuration doesn't mount the host's Docker socket by default.

Access to that socket can allow creating containers with access to the host system. The skill treats it as an explicit option for needs like Testcontainers, and explains the risk.

It also uses per-project volumes to keep tool configuration and sessions across environment rebuilds. That persistence saves you from logging in again, but it means those volumes hold information worth protecting.

## AGENTS.md: shared instructions, different configurations

When you switch between agents, another problem appears: each one may receive a different version of the project's rules.

configurar-entorno-desarrollo puts the shared instructions in AGENTS.md: environment, commands, conventions, temporary files and limits on what the agent may do.

Tool-specific details stay in their own files. For example, CLAUDE.md imports the shared instructions and adds Claude Code's particulars.

There's an important distinction behind this split:

> An instruction written in Markdown doesn't replace a permissions configuration.

Asking the agent to act carefully and configuring what it can run are different measures. We need both.

MCP servers work similarly: sharing the intent doesn't mean sharing the format. The skill keeps the same chosen servers in the files each agent needs.

## Looked-up versions and validations: less improvisation

Another sound decision is not asking the model to remember current versions.

The procedure includes a script that looks up the tools the templates pin. If a lookup fails, it provides fallback values and requires saying so in the summary.

It also asks you to check:

- Script syntax.
- JSON and TOML files.
- Compose configuration.
- Devcontainer configuration.
- Template placeholders that were never replaced.

These checks catch important errors, but they have limits.

**A valid file doesn't prove the environment works end to end.** You have to build it, open it and test the integrations. The repository includes tools to validate and build generated environments, and recommends testing with different agents.

Nor should pinned versions be confused with absolute reproducibility: base images, features and external downloads can still introduce changes if they aren't fully pinned.

## How to get started

The repository documents installation through the skills CLI:

```
npx skills add cbsumastre/agent-skills --skill configurar-entorno-desarrollo -g
```

It's worth checking the requirements and options in the [README](https://github.com/cbsumastre/agent-skills#readme), especially the installation for each agent.

An initial request could be:

> Set up the environment for an API with FastAPI and PostgreSQL. I want to work with Codex and I don't need Docker inside the container.

Later on:

> Review the environment and propose the necessary updates without changing major versions.

And before sharing it:

> Prepare the repository for GitHub. Show me the changes before applying them.

These are usage examples, not the results of a test or benchmark.

## What it provides, and what it doesn't try to solve

Its main value isn't producing a Dockerfile faster. It's **keeping related decisions together that normally end up scattered across files and conversations**.

It makes sense when you create several projects, switch between agents, or want to keep a consistent way of working.

It also has costs: Docker uses resources, integrations evolve, and the references need upkeep. It also bakes in specific preferences — VS Code, Compose, certain conventions — that won't necessarily suit every team.

It isn't a deployment solution, a full CI system, or a substitute for human review.

It's a reusable procedure for preparing and looking after the development environment.

## Conclusion

The most interesting idea in configurar-entorno-desarrollo isn't asking an AI to configure tools.

It's to stop explaining from scratch how we want to work.

A good skill keeps decisions, documents their reasons and sets limits. Templates provide structure; scripts handle concrete tasks; the agent adapts the procedure to the project.

The result still needs review and testing. But the starting point no longer depends on an improvised conversation.

**Automating the environment isn't just about creating files: it's about making a way of working explicit.**

---

Repository: [cbsumastre/agent-skills](https://github.com/cbsumastre/agent-skills) · License: MIT
