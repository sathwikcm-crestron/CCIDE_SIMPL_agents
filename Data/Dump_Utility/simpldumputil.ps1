# Function to get filename without extension
function Get-FilenameWithoutExtension {
    param (
        [string]$filePath
    )
    return [System.IO.Path]::GetFileNameWithoutExtension($filePath)
}

# Function to get path without the file
function Get-PathWithoutFile {
    param (
        [string]$filePath
    )
    return [System.IO.Path]::GetDirectoryName($filePath)
}

# Function to rename file
function Rename-File {
    param (
        [string]$filePath,
        [string]$newName
    )
    $newFilePath = (Get-PathWithoutFile -filePath $filePath) + "\" + $newName
    if (Test-Path -Path $newFilePath) {
        Remove-Item -Path $newFilePath -Force
    }

    $tempFilePath = "$($filePath).temp"
    
    Copy-Item -Path $filePath -Destination $tempFilePath

    
    Rename-Item -Path $filePath -NewName $newName

    Copy-Item -Path $tempFilePath -Destination $filePath

    Remove-Item -Path  $tempFilePath -Force
}

# Function to unzip a file
function Unzip-File {
    param (
        [string]$zipFilePath,
        [string]$destinationPath
    )
    Expand-Archive -Path $zipFilePath -DestinationPath $destinationPath
}

# Function to create a dump folder
function Create-DumpFolder {
    param (
        [string]$dumpPath
    )
    if (Test-Path -Path $dumpPath) {
        write "Dump folder exist so deleting it."
        # Remove-Item -Path $dumpPath -Recurse -Force
        rimraf $dumpPath
    }
    New-Item -ItemType Directory -Path $dumpPath
}

# Function to copy files to dump folder
function Copy-FilesToDump {
    param (
        [string]$sourceFilePath1,
        [string]$sourceFilePath2,
        [string]$dumpPath
    )

    write "path1 "$sourceFilePath1 " path2 "$sourceFilePath2 " dest "$dumppath

    $tempFilePath1 = "$($sourceFilePath1).temp"
    Copy-Item -Path $sourceFilePath1 -Destination $tempFilePath1
    Copy-Item -Path $sourceFilePath1 -Destination $dumpPath
    Copy-Item -Path $tempFilePath1 -Destination $sourceFilePath1
    Remove-Item -Path $tempFilePath1 -Force

    # Legacy baseline LPZs are stored without a .sig file.
    if (Test-Path -Path $sourceFilePath2) {
        Copy-Item -Path $sourceFilePath2 -Destination $dumpPath
    }
    else {
        Write-Output "No .sig file at $sourceFilePath2; continuing without it."
    }
}


function Invoke-DumpUtility {
    param (
        [string]$programName
    )
    $bundledExe = Join-Path $PSScriptRoot "SimplDumpUtility.exe"
    if (Test-Path -Path $bundledExe) {
        & $bundledExe $programName
        # The bundled exe writes into a nested .\dump folder; callers expect files in the current folder.
        if (Test-Path -Path ".\dump") {
            Copy-Item -Path ".\dump\*" -Destination "." -Recurse -Force
        }
    }
    else {
        simpldumputility $programName
    }
}


# Function to compare files
function Compare-Files {
    param (
        [string]$filePath1,
        [string]$filePath2
    )
    foreach ($path in @($filePath1, $filePath2)) {
        if (-not (Test-Path -Path $path)) {
            Write-Output "Dump file was not generated: $path"
            exit 1
        }
    }
    $comparisonResult = Compare-Object -ReferenceObject (Get-Content $filePath1) -DifferenceObject (Get-Content $filePath2)
    if ($comparisonResult) {
        Write-Output "Files are different:"
        $comparisonResult | ForEach-Object { Write-Output $_ }
    }
    else {
        Write-Output "Files are identical."
    }
}




$filesPath = Read-Host -Prompt "Enter Project Simpl program Path"


$filecPath = Read-Host -Prompt "Enter Project construct program Path"

write "Entered simpl path "$filesPath
write "Entered construct path "$filecPath

write "---------- SIMPL file execution -------------------"
# Fetch filename without extension
$filenameWithoutExtension = Get-FilenameWithoutExtension -filePath $filesPath
Write-Output "Filename without extension: $filenameWithoutExtension"

# Get path without the file
$pathWithoutFile = Get-PathWithoutFile -filePath $filesPath
Write-Output "Path without file: $pathWithoutFile"

$zipfile = $filenameWithoutExtension + ".zip"
# Rename file to abc.txt
Rename-File -filePath $filesPath -newName $zipfile


$dumpPath = $pathWithoutFile + "\dump"
# Create dump folder
Create-DumpFolder -dumpPath $dumpPath

$dumpPath = $dumpPath + "\"

$sp1 = "$pathWithoutFile\" + $filenameWithoutExtension + ".zip"
$sp2 = "$pathWithoutFile\" + $filenameWithoutExtension + ".sig"

# Copy files to dump folder
Copy-FilesToDump -sourceFilePath1 $sp1 -sourceFilePath2 $sp2 -dumpPath $dumpPath

$unzipfilepath = $dumpPath + $filenameWithoutExtension + ".zip"
# Unzip the file
Unzip-File -zipFilePath $unzipfilepath  -destinationPath $dumpPath

cd $dumpPath 

Invoke-DumpUtility $filenameWithoutExtension

$cp1 = $dumpPath + $filenameWithoutExtension + "_SymbolDebugDump.txt"

write "Path for simpl txt for compare" +$cp1

###################### Construct file 

write "---------- Construct file execution -------------------"
# Fetch filename without extension
$filenameWithoutExtension2 = Get-FilenameWithoutExtension -filePath $filecPath
Write-Output "Filename without extension2: $filenameWithoutExtension2"

# Get path without the file
$pathWithoutFile2 = Get-PathWithoutFile -filePath $filecPath
Write-Output "Path without file2: $pathWithoutFile2"

$zipfile2 = $filenameWithoutExtension2 + ".zip"

# Rename file
Rename-File -filePath $filecPath -newName $zipfile2


$dumpPath2 = $pathWithoutFile2 + "\dump"
# Create dump folder
Create-DumpFolder -dumpPath $dumpPath2

$dumpPath2 = $dumpPath2 + "\"

$csp1 = "$pathWithoutFile2\" + $filenameWithoutExtension2 + ".zip"
$csp2 = "$pathWithoutFile2\" + $filenameWithoutExtension2 + ".sig"

# Copy files to dump folder
Copy-FilesToDump -sourceFilePath1 $csp1 -sourceFilePath2 $csp2 -dumpPath $dumpPath2

$unzipfilepath2 = $dumpPath2 + $filenameWithoutExtension2 + ".zip"
# Unzip the file
Unzip-File -zipFilePath $unzipfilepath2  -destinationPath $dumpPath2

cd $dumpPath2 

Invoke-DumpUtility $filenameWithoutExtension2

$cp2 = $dumpPath2 + $filenameWithoutExtension2 + "_SymbolDebugDump.txt"
write "Path for construct txt for compare" +$cp2

# Compare files
Compare-Files -filePath1 $cp1 -filePath2 $cp2
