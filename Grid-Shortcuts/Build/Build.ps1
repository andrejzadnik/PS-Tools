<#
Copyright 2026 Andrej Zadnik
#>

######################
# Global variables
######################
$Input_file_dir = Join-Path -Path $PSScriptRoot -ChildPath "..\Src\GridShortcuts.ps1"
$Icon = Join-Path -Path $PSScriptRoot -ChildPath "Icon.ico"

$Output_file = "GridShortcuts.exe"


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

New-Item -Path "$PSScriptRoot\Build" -Name "Legacy" -ItemType "Directory" -Force
New-Item -Path "$PSScriptRoot\Build" -Name "Core" -ItemType "Directory" -Force

Import-Module PS2EXE.Core
Invoke-PS2EXE -InputFile $Input_file_dir -output "$PSScriptRoot\Build\Legacy\$Output_file" -Title "GridShortcuts" -Product "GridShortcuts" -Copyright "Copyright © 2026 Andrej Zadnik" -Version "1.0.0"-noConsole -IconFile $Icon
Invoke-PS2EXE -InputFile $Input_file_dir -output "$PSScriptRoot\Build\Core\$Output_file" -Core -PowerShellVersion "7.6.1" -TargetFramework "net11.0" -TargetOS Windows -x64 -Title "GridShortcuts" -Product "GridShortcuts" -Copyright "Copyright © 2026 Andrej Zadnik" -Version "1.0.0" -noConsole -PublishSingleFile -IconFile $Icon