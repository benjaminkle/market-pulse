###Setup auto
Environment: 
	-androidsdk.
	-Open MangoF_buff_click.txt, set correct path: SDK_PLATFORM_TOOLS_PATH.
	-In case running multiple bluestack intances, start for Elf buff first -> get default port 5555 -> Instance setting -> Advanced -> Enable Android Debug Bridge (ADB)
Open game set precondition:
	-Elf buff does not join any team.
	-Elf buff should not create and lead any team.
	-Disable auto accept team invitation.
	-Expand top bar to show Button "Treo Máy"
Run auto: open cmd/powershell: .\auto_buff.cmd, Stop -> Press CTRL + C