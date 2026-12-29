<#
Copyright 2026 Andrej Zadnik
#>

#Get-Module -ListAvailable
#import-module CimCmdlets

if ($MyInvocation.MyCommand.CommandType -eq "ExternalScript") {
    $ScriptPath = Split-Path -Parent -Path $MyInvocation.MyCommand.Definition
} else {
    $ScriptPath = Split-Path -Parent -Path ([Environment]::GetCommandLineArgs()[0])
    if (-not $ScriptPath) {
        $ScriptPath = "."
    }
}

######################
# Global variables
######################

# Initialize global array
$global:AvaliblePorts = @()

$global:VID_LookupTable = @{
  "0x0403" = " (Future Technology Devices International, Ltd)";
  "0x0557" = " (ATEN GMBH)"
  "0x0483" = " (STMicroelectronics)"
  "0x10c4" = " (Silicon Labs)"
  "0x04d8" = " (Microchip Technology, Inc.)"
  "0x03eb" = " (Atmel Corp.)"
  "0x303a" = " (Espressif Incorporation)"
  "0x0665" = " (Cypress Semiconductor)"
  "0x04b4" = " (Cypress Semiconductor Corp.)" 
  "0x11f6" = " (Prolific)" 
  "0x0c26" = " (Prolific Technology Inc.)" 
  "0x067b" = " (Prolific Technology Inc.)"
  "0x1a86" = " (Nanjing Qinheng Microelectronics Co., Ltd.)"
}

######################
# Functions
######################

#DetectCOMs
function DetectCOMs{

    $global:AvaliblePorts
  
    if($global:AvaliblePorts.Length -eq 1){
        $global:AvaliblePorts.Rows.Remove(1)
    }
    
    #Local variables
    $COMs_PID = @()
    $COMs_VID = @()
    $COMs_SN = @()

    #Find all Serial Ports and connected USBs
    $Devices_List = Get-CimInstance Win32_PnPEntity | Where-Object {{($_.PNPClass -eq "Ports") -or ($_.PNPClass -eq "USB")} -and ($_.Status -eq "OK") -and ($_.Manufacturer -ne "(Standard port types)")}
    
    #Filter Serial Ports and connected USBs
    $COMs_List = $Devices_List | Where-Object {($_.PNPClass -eq "Ports")} #Filter and store all COMs
    $USBs_List = $Devices_List | Where-Object {($_.PNPClass -eq "USB")} #Filter and store all USB devices
    
    #if any COM exists
    if($COMs_List)
    {
        $AvaliblePorts = @()
        $COMs_DevicesNames = @()
        $COMs_VID = @()
        $COMs_PID = @()
        $COMs_SN = @()
        $COMs_skip_SN = 1

        # Locate Name of connected USB COMs
        foreach($item in $COMs_List.Name){
            $COMs_DevicesNames = $COMs_DevicesNames + $item
        }

        # Locate VID, PID and SN of connected USB COMs
        foreach($item1 in $COMs_List.PNPDeviceID){
            $COMs_PNPDeviceID = $item1.split('\').split('&').split('+').Replace("VID_","").Replace("PID_","")
            
            $COMs_VID = $COMs_VID + $COMs_PNPDeviceID[1]
            $COMs_PID = $COMs_PID + $COMs_PNPDeviceID[2]

            $COMs_skip_SN = 1

            foreach($item2 in $USBs_List.PNPDeviceID){
                $USBs_PNPDeviceID = $item2.split('\').split('&').split('+').Replace("VID_","").Replace("PID_","")

                if(($COMs_PNPDeviceID[1] -eq $USBs_PNPDeviceID[1]) -and ($COMs_PNPDeviceID[2] -eq $USBs_PNPDeviceID[2])){
                    
                    if($USBs_PNPDeviceID.length -eq 4){
                        $COMs_SN = $COMs_SN + $USBs_PNPDeviceID[3]
                        $COMs_skip_SN = 0
                    }
                }
             }

            if($COMs_skip_SN -eq 1){
                $COMs_SN = $COMs_SN + '---'
            }   
        }

        #COMs table assembly
        for($i = 0;$i -lt $COMs_VID.Length;$i++){
            $row = "" | Select-Object Item, DevicesNames, VID, PID, SN
            $row.Item = $i+1
            $row.DevicesNames = $COMs_DevicesNames[$i]
            $VID_str = '0x'+$COMs_VID[$i]
            $row.VID = $VID_str+$global:VID_LookupTable.$VID_str
            $row.PID = '0x'+$COMs_PID[$i];
            $row.SN = $COMs_SN[$i]
            $AvaliblePorts += $row  
        }
        #Write-Host $AvaliblePorts
        #return , $AvaliblePorts | Format-Table #Output of global:AvaliblePorts variable in console
        #$global:AvaliblePorts | Out-GridView -Title "USB to Serial Port finder" Output of global:AvaliblePorts variable in GridView
        return ,$AvaliblePorts
    }
}


function OpenPopupMessage
{
    Param
    (
        [Parameter(Mandatory=$true)]
        [string] $title,
        [Parameter(Mandatory=$true)]
        [string] $message,
        [Parameter(Mandatory=$true)]
        [string] $type,
        [Parameter(Mandatory=$false)]
        [string] $timeout
    )

    $Ans_LookupTable = @{
        1 = "OK";
        2 = "CANCEL";
        3 = "ABORT";
        4 = "RETRY";
        5 = "IGNORE";
        6 = "YES";
        7 = "NO";
    }

    switch($type){
        "Stop" {
            $icon = 16
            $button_type = 2 # ABORT/RETRY/IGNORE
        }
        "Question" {
            $icon = 32
            $button_type = 4 # YES/NO
        }
        "warning"{
            $icon = 48
            $button_type = 4 # YES/NO
            #$button_type = 5 # RETRY/CANCEL
        }
        "Information" {
            $icon = 64
            $button_type = 0 # OK
        }
    }

    $shell = New-Object -ComObject WScript.Shell
    $value = ($shell.Popup($message, $timeout, $title, $button_type + $icon + 4096))

    return $Ans_LookupTable[$value]
}


function DialogWindow{
     Param
    (
        [Parameter(Mandatory=$false, Position=0)]
        [string] $Option, 
        <#
        OpenFile
        OpenFolder
        SaveFile
        #>
        [Parameter(Mandatory=$false, Position=1)]
        [string] $InitialDir,
        [Parameter(Mandatory=$false, Position=2)]
        [string] $FileFilter
        <# 
        Example:       
        "Image Files(*.BMP;*.JPG;*.GIF;*PNG)|*.BMP;*.JPG;*.GIF;*.PNG"
        "Image Files(*.BMP;*.JPG;*.GIF)|*.BMP;*.JPG;*.GIF|All files (*.*)|*.*""
        "txt files (*.txt)|*.txt|All files (*.*)|*.*"
        "csv files (*.csv)|*.csv"
        "All files (*.*)|*.*"
        #>
    )

    [System.Reflection.Assembly]::LoadWithPartialName("System.windows.forms") | Out-Null
    
    if($Option -eq "OpenFile"){
        $OpenDialog = New-Object System.Windows.Forms.OpenFileDialog

        if($FileFilter){
            $OpenDialog.filter = $FileFilter
        }

        if($InitialDir){
            $OpenDialog.initialDirectory = $InitialDir
        }

        $OpenDialog.ShowDialog() | Out-Null
        
        return  $OpenDialog.filename
    }

    elseif($Option -eq "OpenFolder"){
        $OpenDialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $OpenDialog.ShowDialog() | Out-Null

        return  $OpenDialog.SelectedPath
    }

    elseif($Option -eq "SaveFile"){
        $OpenDialog = New-Object System.Windows.Forms.SaveFileDialog

        if($FileFilter){
            $OpenDialog.filter = $FileFilter
        }

        if($InitialDir){
            $OpenDialog.initialDirectory = $InitialDir
        }
        $OpenDialog.ShowDialog() | Out-Null

        return $OpenDialog.FileName
    }
}


#DetectCOMs
function Save2CSV{
     $export_path = DialogWindow -Option SaveFile -InitialDir $ScriptPath -FileFilter "csv files (*.csv)|*.csv"
    if($export_path){
        $OUT_Data_Grid.ItemsSource | Export-Csv -Path $export_path -Delimiter ';'
        start-process -FilePath $export_path
    }
}

######################
# Load WPF Assemblies
######################
Add-Type -AssemblyName PresentationFramework


######################
# XAMAL Objects
######################
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    Width="800"
    Height="400"
    Title="USB Serial Port Info 1.0.0"
    WindowStartupLocation="CenterScreen"
    Topmost='False'
    >

    <Grid>
        <Grid.ColumnDefinitions>
			<ColumnDefinition Width="*" />
	    </Grid.ColumnDefinitions>

        <Grid.RowDefinitions>
            <RowDefinition Height="20" />
			<RowDefinition Height="*" />
            <RowDefinition Height="60" />
		</Grid.RowDefinitions>

        <!-- top panel -->
        <DockPanel Grid.Row="0" Grid.Column="0" Margin="10,0,10,0">
            <Menu DockPanel.Dock="Top" Background = "White">
                <MenuItem Header="_File">
                    <MenuItem Header="_Exit" InputGestureText="Ctrl+Q" x:Name="Toolbar_BTN_Exit" />
                </MenuItem>

                <MenuItem Header="_Tools">
                    <MenuItem Header="_Scan" InputGestureText="Spacebar" x:Name="Toolbar_BTN_Scan" />
                    <MenuItem Header="_Save to csv" InputGestureText="Ctrl+S" x:Name="Toolbar_BTN_Save" />
                </MenuItem>

                <MenuItem Header="_Help">
                    <MenuItem Header="_About" InputGestureText="Ctrl+H" x:Name="Toolbar_BTN_About" />
                </MenuItem>
            </Menu>
        </DockPanel>


        <!-- Table -->
        <DataGrid x:Name="OUT_Data_Grid" Grid.Row="1" Grid.Column="0" Margin="10,10,10,0"
            CanUserAddRows ='False'
            IsReadOnly ='False'
            CanUserDeleteRows ='False'
            CanUserSortColumns = 'False'/>


        <!-- Scan button -->
        <Button x:Name = "BTN_Scan" Grid.Row="2" Grid.Column="0" Margin="10,10,10,10"
            FontSize="12"
            FontWeight="Bold" 
            Content = 'Scan'
            ToolTip = "Find all USB Serial Ports"/>


        <!-- Help window -->
        <Popup x:Name="Loading_PopUp" Placement="Center" IsOpen="False" Width="320" Height="210" Grid.Row="1" Grid.Column="0">
            <Border CornerRadius="0"  Background="White" BorderThickness="0.5" DockPanel.Dock="Top">
                <StackPanel Orientation="Vertical"  Margin="5">

                    <Label FontSize="18" FontWeight="Bold"> USB Serial Port Info </Label>
                    <Label> Version: 1.0.0 </Label>
                    <Label> Copyright &#169; 2026 Andrej Zadnik </Label>
                    <Label x:Name="Go2Github">
                        <Hyperlink NavigateUri="https://github.com/andrejzadnik">
                        https://github.com/andrejzadnik
                        </Hyperlink>  
                    </Label>

                    <Separator/>

                    <TextBlock VerticalAlignment="Center" Margin="5">
                        This program comes with absolutely no warranty. <LineBreak/>
                        See the https://opensource.org/license/mit for detail.
                    </TextBlock>

                    <Separator/>

                    <Button x:Name="Toolbar_BTN_OK"
                        Margin="0,5,0,0"
                        Height="25"
                        Content='Ok'
                        VerticalAlignment = "Stretch"
                        HorizontalAlignment = "Stretch"
                        ToolTip="Close info window"/>
                    
                </StackPanel>
            </Border>
        </Popup>
    </Grid>

</Window>
"@

$reader = (New-Object System.Xml.XmlNodeReader $xaml)
$Window = [Windows.Markup.XamlReader]::Load($reader)


######################
# connect to Controls
######################

$xaml.SelectNodes("//*[@*[contains(translate(name(.),'n','N'),'Name')]]")  | ForEach-Object {
New-Variable  -Name $_.Name -Value $Window.FindName($_.Name) -Force
}

$OUT_Data_Grid.ItemsSource = $global:AvaliblePorts


######################
# Buttons and Events
######################

$Toolbar_BTN_Scan.Add_Click({
   $OUT_Data_Grid.ItemsSource = DetectCOMs 
})

$BTN_Scan.Add_Click({
   $OUT_Data_Grid.ItemsSource = DetectCOMs 
})

$Toolbar_BTN_Exit.Add_Click({
  $Window.Close()
})

$Toolbar_BTN_About.Add_Click({
    $Loading_PopUp.IsOpen = $true
})

$Toolbar_BTN_OK.Add_Click({
    $Loading_PopUp.IsOpen = $false
})

$Toolbar_BTN_Save.Add_Click({
    Save2CSV
})

$Go2Github.Add_PreviewMouseDown({
    start-process -FilePath "https://github.com/andrejzadnik"
    $Loading_PopUp.IsOpen = $false
})

$Window.add_KeyUp({
    param
    (
        [Parameter(Mandatory)][Object]$sender,
        [Parameter(Mandatory)][Windows.Input.KeyEventArgs]$keyboard
    )
    
    if([System.Windows.Input.Keyboard]::IsKeyDown("LeftCtrl")){
        switch($keyboard.Key)
        {
            "Q"{$Window.Close()}
            "H"{$Loading_PopUp.IsOpen = $true}
            "S"{Save2CSV}
        }
    }

    elseif($keyboard.key -eq "Space")
    {
        $OUT_Data_Grid.ItemsSource = DetectCOMs 
    }
})


######################
# Display window
######################
$Window.Topmost = $false
$Window.ShowDialog() | Out-Null