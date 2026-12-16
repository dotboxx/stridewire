# 8. Extending it

**English** · [Español](es/08-ampliar.md)

The valuable part isn't the calorie app: it's that **your AI can write to your watch and your watch can ask your AI for things**. That opens up much more. Some ideas, from easier to more ambitious:

## Ideas

**A coach that adapts every morning**
A Claude scheduled task (or a Vercel cron that calls an AI) reads your sleep, HRV and training load, decides whether today is a quality day or an easy one, and sends the workout to the watch with a one-line reason. All the pieces exist: `enviar_entreno` plus a Garmin connector.

**An in-run data field**
A Connect IQ *data field* that shows the current step's target live along with a message from your coach ("10 s too fast, ease off").

**A daily brief on the wrist**
Calendar, important emails, deadlines or project status, summarized by the AI in three lines for a glance. Be careful about what data goes through the bridge: store summaries only.

**Quick questions from the watch**
Preset buttons on the watch ("what do I have today?", "how did I sleep?") that leave a request on the bridge; an AI task answers it and the watch shows the reply a few minutes later. The watch has no keyboard, so this works with fixed options.

**Logging from the watch**
"+1 glass of water" or "my usual breakfast": the watch `POST`s to the bridge and the Claude app imports it when it opens.

**Routes**
Connect IQ can also download `.GPX` files as courses. Ask the AI for "an 8 km loop through the park" and send it the same way as workouts.

**Other sports**
`lib/fit.js` uses `sport: "running"`. Change it to get cycling (with power targets), swimming or strength.

**Multiple users**
One token per person, each summary at `users/<id>/resumen.json`, and a watch setting to pick the user. That way you can share it with a team or your athletes.

**Other watch brands**
See [10-other-brands.md](10-other-brands.md).

## Building it with your AI

To extend it, open the project in an AI that can read and edit files (Claude Code, Codex, Cursor…) and start with something like:

```
Read README.md and docs/01-architecture.md to understand the project.
I want to add <your idea>. Before writing code, propose what changes in
the bridge (bridge/), the watch app (watch/) and the Claude app (claude-app/),
and how I'll test it. Keep the code style and don't commit secrets.
```

Recommendations:
- **Test the bridge with `npm test`** before deploying; add a test for each new tool.
- **Build the watch app often** (`./watch/build.sh`): Monkey C checks types at compile time and its errors are clear.
- **The simulator doesn't test everything**: `.FIT` downloads and `exitTo` have to be tested on the real watch.
- **Tool schemas can't nest more than 8 levels** in Claude artifacts; if the coach stops answering with an error like that, flatten the schema.
- Garmin limits background work to **once every 15 minutes**: design around that.

## Contributing
Issues and pull requests are welcome: tested watches, translations of the watch and Claude apps, other sports, other platforms for the bridge, other watch brands.
