# Prompt for language
$language = Read-Host "Choose language (en/fr)"

switch ($language.ToLower()) {
    'en' {
        $openFileLabel = "Open with VS Code"
        $openFolderLabel = "Open Folder with VS Code"
    }
    'fr' {
        $openFileLabel = "Ouvrir avec VS Code"
        $openFolderLabel = "Ouvrir le dossier avec VS Code"
    }
    Default {
        Write-Host "❌ Invalid language choice. Please enter 'en' or 'fr'."
        exit 1
    }
}

# Get full Code.exe path and escape
$codePath = "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe"
$codePathEscaped = $codePath -replace '\\', '\\'

# Define output path
$regFile = Join-Path -Path $PWD -ChildPath "vscode-context-menu-$language.reg"

# Generate .reg content
$regContent = @"
Windows Registry Editor Version 5.00

; Open files
[HKEY_CLASSES_ROOT\*\shell\Open with VS Code]
@="$openFileLabel"
"Icon"="$codePathEscaped,0"

[HKEY_CLASSES_ROOT\*\shell\Open with VS Code\command]
@="\"$codePathEscaped\" \"%1\""

; Right click ON a folder
[HKEY_CLASSES_ROOT\Directory\shell\vscode]
@="$openFolderLabel"
"Icon"="$codePathEscaped,0"

[HKEY_CLASSES_ROOT\Directory\shell\vscode\command]
@="\"$codePathEscaped\" \"%1\""

; Right click INSIDE a folder (background)
[HKEY_CLASSES_ROOT\Directory\Background\shell\vscode]
@="$openFolderLabel"
"Icon"="$codePathEscaped,0"

[HKEY_CLASSES_ROOT\Directory\Background\shell\vscode\command]
@="\"$codePathEscaped\" \"%V\""
"@

# Save to file
Set-Content -Path $regFile -Value $regContent -Encoding Unicode

# Confirm file written
if (Test-Path $regFile) {
    Write-Host "`Registry file successfully saved at: $regFile"
} else {
    Write-Error "`Failed to write .reg file. Check permissions and current directory."
}
