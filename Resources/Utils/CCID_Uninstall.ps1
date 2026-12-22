# Get the current user
$currentUser = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
 
# Remove the domain name
$userName = $currentUser.Split('\')[1]
 
write $userName
 
# Print the current user without the domain name
Write-Output "Current User name is $userName"
 
if (Test-Path "C:\Program Files\Crestron Electronics Inc\Crestron Construct\Uninstall Crestron Construct.exe")
{ write "Uninstalling construct all users"
    Start-Process -Wait -FilePath "C:\Program Files\Crestron Electronics Inc\Crestron Construct\Uninstall Crestron Construct.exe" -ArgumentList /S,/v,/qn -passthru
    Start-Sleep -Seconds 20
}
if (Test-Path "C:\Users\$userName\AppData\Local\Programs\Crestron Construct\Uninstall Crestron Construct.exe")
{
write "Uninstalling construct for user "$username
    Start-Process -Wait -FilePath "C:\Users\$userName\AppData\Local\Programs\Crestron Construct\Uninstall Crestron Construct.exe" -ArgumentList /S,/v,/qn -passthru
    Start-Sleep -Seconds 20
}
if (Test-Path "C:\ProgramData\Crestron\crestron-construct\AppStorage")
{
write "Deleting dir C:\ProgramData\Crestron\crestron-construct "
    rm -r -fo C:\ProgramData\Crestron\crestron-construct\AppStorage
}
if (Test-Path "C:\Users\$username\AppData\Roaming\crestron-construct\AppStorage")
{
write "Deleting dir C:\Users\$username\AppData\Roaming\crestron-construct\AppStorage "
    rm -r -fo "C:\Users\$username\AppData\Roaming\crestron-construct\AppStorage"
}
if (Test-Path "C:\Users\$username\Documents\Solutions")
{
write "Deleting dir C:\Users\$username\Documents\Solutions"
    rm -r -fo "C:\Users\$username\Documents\Solutions"
}
if (Test-Path "C:\Users\$username\Documents\Crestron\Crestron Construct\Solutions")
{
write "Deleting dir C:\Users\$username\Documents\Crestron\Crestron Construct\Solutions"
    rm -r -fo "C:\Users\$username\Documents\Crestron\Crestron Construct\Solutions"
}