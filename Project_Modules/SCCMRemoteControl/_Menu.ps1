# ---------------------------------------------------------------------------
# Menu registration for the SCCMRemoteControl module.
# Contributes the Remote Control button to the "SCCM" row of the ADComputer
# menu. Needs only the SCCM console (CmRcViewer.exe), not the SCCM API, so it
# can be enabled without SCCMPrimaryUser.
# ---------------------------------------------------------------------------

Register-CLIMenuButton -Type "ADComputer" -Function "" -MenuRow "SCCM" -Order 10 `
    -Name "ADComputer.SCCM.RemoteControl" -Text "Run SCCM &Remote Control" `
    -Object { Invoke-SCCMRemoteControl_GUI $args[0] }
