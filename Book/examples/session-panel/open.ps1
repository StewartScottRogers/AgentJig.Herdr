# The action: opens the panel. A keybinding can call an action, not a pane.
$herdr = if ($env:HERDR_BIN_PATH) { $env:HERDR_BIN_PATH } else { 'herdr' }
& $herdr plugin pane open --plugin agentjig.session-panel --entrypoint panel
exit $LASTEXITCODE
