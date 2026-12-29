#Grid Shortcuts

Grid Shortcuts is an application that allows you to launch executable files and console commands using shortcuts arranged in a grid. For better organization and visibility, shortcuts can also be grouped into separate tabs.

Each shortcut can be configured with the following properties:

- **Name** - The name displayed on the shortcut.
- **Tooltip** - A description displayed when hovering over the shortcut.
- **Optional Background** -A custom background image (specified by a file path or Base64-encoded string).
- **Execution Mode** – Defines how the program or application is launched when the shortcut is selected.
- **Executable File or Shell** – Specifies the executable file to launch or the shell to use (PowerShell or Command Prompt). When using a shell, a code block or command-line arguments can also be provided.
- **Working Directory** – The working directory used when launching the program or command.
- **Run as Administrator** - Specifies whether the program or command should be launched with administrator privileges.

#Minimum requirements:

Legacy build:
- Windows OS with PowerShell 5.x

Core build: 
- .NET 10.0 Desktop Runtime (https://dotnet.microsoft.com/en-us/download/dotnet/thank-you/runtime-desktop-10.0.7-windows-x64-installer?cid=getdotnetcore)
- Powershell (https://github.com/powershell/powershell/releases)