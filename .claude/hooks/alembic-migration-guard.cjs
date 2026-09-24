#!/usr/bin/env node
/**
 * alembic-migration-guard.cjs — warn when a SQLAlchemy model file is edited
 * without a matching Alembic migration in the same session.
 *
 * PreToolUse (Edit/Write on backend/**\/models*.py) — non-blocking: prints a
 * reminder to stderr ("run `alembic revision --autogenerate`") and exits 0.
 * Best-effort: any internal error exits 0 so it never wedges a session.
 */

const MODEL_PATH_RE = /backend\/.*models.*\.py$/;

function main() {
  let raw = "";
  process.stdin.on("data", (chunk) => {
    raw += chunk;
  });
  process.stdin.on("end", () => {
    try {
      const input = JSON.parse(raw || "{}");
      const filePath = input.tool_input?.file_path || "";
      if (MODEL_PATH_RE.test(filePath.replace(/\\/g, "/"))) {
        process.stderr.write(
          "alembic-migration-guard: SQLAlchemy model changed — run " +
            "`alembic revision --autogenerate -m \"<message>\"` before committing.\n",
        );
      }
    } catch {
      // best-effort only
    }
    process.exit(0);
  });
}

main();
