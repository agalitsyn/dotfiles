# two-agent-mailbox-chat cookbook recipe: Codex must run without the shared background server,
# or its hooks run with another pane's ids, and mailbox-chat.py needs this pane's AGTERM_* ids
# in tool subprocesses.
if [[ -n $AGTERM_SESSION_ID ]]; then
  function codex() {
    command codex --no-daemon \
      -c "shell_environment_policy.set.AGTERM_SESSION_ID=\"$AGTERM_SESSION_ID\"" \
      -c "shell_environment_policy.set.AGTERM_PANE_ID=\"$AGTERM_PANE_ID\"" \
      "$@"
  }
fi

# Manual twin of the do-task-with-codex launch (scripts/open-task.sh): same flags and READY prompt.
alias acx="codex --ask-for-approval never --sandbox danger-full-access -c check_for_update_on_startup=false 'Answer with the single word READY.'"
