#!/usr/bin/env bash
# Take a Jira ticket into work before its session opens: assign it to me and move it to In Progress
# along the workflow. acli cannot add a ticket to a sprint, so the sprint is only checked here and the
# caller adds it through the Atlassian MCP. One line per check on stdout:
#   assignee: kept | assigned (was <email>|unassigned)
#   status: kept In Progress | moved <from> -> In Progress | left <status>
#   sprint: ok <id> <name> | add <id> <name> | none <reason>
set -euo pipefail

key=${1:?usage: take-ticket.sh <KEY>}
[[ $key =~ ^[A-Z][A-Z0-9]+-[0-9]+$ ]] || { echo "not a ticket key: $key" >&2; exit 2; }
project=${key%-*}
# Sprint is a custom field; customfield_10020 is the one this site uses.
sprint_field=customfield_10020

me=$(acli jira auth status | awk '/Email:/ { print $2; exit }')
[[ -n $me ]] || { echo "cannot read the acli account's email from acli jira auth status" >&2; exit 2; }

fields() { acli jira workitem view "$key" --fields "status,assignee,$sprint_field" --json | jq -c .fields; }
f=$(fields)

assignee=$(jq -r '.assignee.emailAddress // empty' <<<"$f")
if [[ ${assignee,,} == "${me,,}" ]]; then
  echo "assignee: kept"
else
  acli jira workitem assign --key "$key" --assignee @me --yes >/dev/null
  echo "assignee: assigned (was ${assignee:-unassigned})"
fi

active=$(jq -r --arg sf "$sprint_field" '[.[$sf][]? | select(.state == "active")][0] | select(.) | "\(.id) \(.name)"' <<<"$f")
if [[ -n $active ]]; then
  echo "sprint: ok $active"
else
  # The project's scrum boards; the ticket goes into the one sprint active on them.
  boards=$(acli jira board search --project "$project" --type scrum --json | jq -r '.values[].id')
  sprints=$(for b in $boards; do
    acli jira board list-sprints --id "$b" --state active --json | jq -r '.sprints[]? | "\(.id) \(.name)"'
  done | sort -u)
  case $(grep -c . <<<"$sprints" || true) in
    0) echo "sprint: none no active sprint on the scrum boards of $project" ;;
    1) echo "sprint: add $sprints" ;;
    *) echo "sprint: none several active sprints: $(paste -sd ';' <<<"$sprints")" ;;
  esac
fi

# The DL workflow: Need specification -> To do -> In Progress, Blocked -> In Progress. A ticket already
# in progress or past it (In review, Ready for test, Testing, Done) has no way back and stays put.
status=$(jq -r '.status.name' <<<"$f")
category=$(jq -r '.status.statusCategory.key' <<<"$f")
if [[ $status == "In Progress" ]]; then
  echo "status: kept In Progress"
elif [[ $category != new ]]; then
  echo "status: left $status"
else
  [[ $status != "Need specification" ]] || acli jira workitem transition --key "$key" --status "To do" --yes >/dev/null
  acli jira workitem transition --key "$key" --status "In Progress" --yes >/dev/null
  now=$(fields | jq -r '.status.name')
  [[ $now == "In Progress" ]] || { echo "transition did not reach In Progress: $key is $now" >&2; exit 1; }
  echo "status: moved $status -> In Progress"
fi
