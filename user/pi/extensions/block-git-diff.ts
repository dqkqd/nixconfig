/**
 * Block `git diff` — use `jj diff --no-pager` instead.
 */

import { type ExtensionAPI, isToolCallEventType } from "@earendil-works/pi-coding-agent";

// `git diff`, `git --no-pager diff`, `git -C path diff` — but not `git difftool`.
const GIT_DIFF = /\bgit\b[^|;&]*\sdiff\b/;

const REASON =
  "Blocked: `git diff` — use `jj diff --no-pager` instead.\n" +
  "  jj diff --no-pager                working copy changes\n" +
  "  jj diff --no-pager -r <rev>       changes in a revision\n" +
  "  jj diff --no-pager --from <a> --to <b>\n" +
  "  jj diff --no-pager --stat         summary\n" +
  "Reissue the command with `jj diff --no-pager`.";

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event) => {
    if (!isToolCallEventType("bash", event)) return;

    if (GIT_DIFF.test(String(event.input.command))) {
      return { block: true, reason: REASON };
    }
  });
}
