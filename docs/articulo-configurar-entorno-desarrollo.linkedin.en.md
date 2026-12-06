PUBLISHING NOTES (do not copy into LinkedIn)
- Format: plain-text LinkedIn post (LinkedIn doesn't render Markdown). Limit: 3,000 characters; this text is about 2,000.
- Replace [LINK TO THE ARTICLE] with the dev.to or Medium URL. Links in the body can reduce reach in some cases: if you prefer, paste it as the first comment.
- If you want a long-form article on LinkedIn, use the dev.to or Medium file instead; this is the short companion post.

===== COPY FROM HERE =====

Starting a project isn't just generating an application.

Before the first feature, you have to decide where the code runs, how the database starts, and which instructions AI agents follow. Ask an agent to do it without a shared procedure and every conversation can produce a different environment.

So I wrote about configurar-entorno-desarrollo, a skill (Agent Skills standard) that turns a way of setting up projects into reusable instructions for coding agents.

What I find most interesting:

→ Three modes: new project, adjusting an existing one (minimal edits, respecting your customizations), and preparing the repo for GitHub.

→ Docker Compose from day one, even without a database: adding PostgreSQL or Redis later doesn't change how the environment starts.

→ The app code is generated inside the container, so the host doesn't need every runtime.

→ A single AGENTS.md for shared rules; each agent's specifics live in its own files.

→ It doesn't mount the host's Docker socket by default: a devcontainer doesn't isolate the agent on its own.

→ It looks up versions with a script instead of asking the model to remember them.

And its limits: a valid file doesn't prove the environment works end to end, pinned versions don't guarantee absolute reproducibility, and human review is still needed.

The core idea: automating the environment isn't just creating files, it's making a way of working explicit.

(The skill's name and instructions are in Spanish.)

Full article: [LINK TO THE ARTICLE]
Repository (MIT): https://github.com/cbsumastre/agent-skills

How do you set up your environment when working with coding agents?

#AI #Docker #Devcontainers #AIAgents #SoftwareDevelopment
