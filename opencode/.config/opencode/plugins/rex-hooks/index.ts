import { Plugin } from "@opencode/plugin"
import { execFile } from "node:child_process"

function sessionStart(sessionID: string) {
  return new Promise<string>((resolve) => {
    const child = execFile(
      "rex",
      ["__internal", "session-start", "--agent", "opencode"],
      { timeout: 5000, encoding: "utf8" },
      (error, stdout) => {
        const text = error ? "" : stdout.trim()
        if (!text.startsWith("{")) return resolve(text)
        try {
          const context = JSON.parse(text).hookSpecificOutput?.additionalContext
          resolve(typeof context === "string" ? context.trim() : "")
        } catch {
          resolve("")
        }
      },
    )
    // Older Rex versions may exit without reading stdin.
    child.stdin?.on("error", () => {})
    child.stdin?.end(JSON.stringify({
      session_id: sessionID,
      hook_event_name: "SessionStart",
    }))
  })
}

export default Plugin.define({
  id: "rex-hooks",
  async setup(ctx) {
    // The Rex launcher runs a private OpenCode server per terminal pane.
    if (!process.env.REX_BLOCK) return

    const sessions = new Map<string, string>()
    await ctx.session.hook("prompt", async ({ sessionID }) => {
      if (sessions.has(sessionID)) return
      const text = await sessionStart(sessionID)
      if (text) sessions.set(sessionID, text)
    })

    await ctx.session.hook("context", (event) => {
      const text = sessions.get(event.sessionID)
      if (text) event.system.push({ type: "text", text })
    })
  },
})
