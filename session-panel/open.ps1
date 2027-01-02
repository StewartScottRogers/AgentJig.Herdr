# The action: opens the panel. A keybinding can call an action, not a pane. herdr runs it through panel.ps1.
$herdr = if ($env:HERDR_BIN_PATH) { $env:HERDR_BIN_PATH } else { 'herdr' }
& $herdr plugin pane open --plugin agentjig.session-panel --entrypoint panel
exit $LASTEXITCODE
