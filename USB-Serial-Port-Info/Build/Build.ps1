<#
Copyright 2026 Andrej Zadnik
#>

######################
# Variables
######################
$Input_file_dir = Join-Path -Path $PSScriptRoot -ChildPath "..\Src\USB_Serial_Port_Info.ps1"
$Output_file = "USB_Serial_Port_Info.exe"


######################
# Functions
######################


######################
# Program
######################

if (-Not(Get-Module -ListAvailable -Name PS2EXE.Core)) {
    # PS2EXE.Core module does not exist
    Install-Module PS2EXE.Core
} 

New-Item -Path "$PSScriptRoot" -Name "Legacy" -ItemType "Directory" -Force

Import-Module PS2EXE.Core
Invoke-PS2EXE -InputFile $Input_file_dir -output "$PSScriptRoot\Legacy\$Output_file" -Title "USB Serial Port Info" -Product "USB Serial Port Info" -Copyright "Copyright © 2026 Andrej Zadnik" -Version "1.0.0" -noConsole