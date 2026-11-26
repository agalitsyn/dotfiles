source ~/.config/agterm/agent-status/shell/integration.sh

# Mark the scratch terminal so it can't be mistaken for the main pane (umputun/agterm#239).
# p10k rebuilds PROMPT on every precmd, so the marker is a p10k segment rather than a PROMPT edit.
if [[ $AGTERM_PANE == scratch ]]; then
  function prompt_agterm_scratch() { p10k segment -f magenta -t '[scratch]' }
  POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(agterm_scratch $POWERLEVEL9K_LEFT_PROMPT_ELEMENTS)
fi
