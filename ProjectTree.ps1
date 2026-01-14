# Estensioni utili
$extensions = @(".cs", ".sln", ".csproj")
$excludeFolders = @("bin","obj")

function Show-ProjectTree($folder, $level = 0, $isLast = $true) {
    $folderName = [System.IO.Path]::GetFileName($folder)
    if ([string]::IsNullOrEmpty($folderName)) { $folderName = $folder }

    $indent = ""
    if ($level -gt 0) {
        for ($i = 0; $i -lt $level - 1; $i++) { $indent += "│   " }
        $indent += if ($isLast) { "└─ " } else { "├─ " }
    }

    Write-Output "$indent📁 $folderName"

    $subfolders = Get-ChildItem $folder -Directory | Where-Object { $excludeFolders -notcontains $_.Name } | Sort-Object Name
    $subfolders = $subfolders | Where-Object { (Get-ChildItem $_.FullName -Recurse -File | Where-Object { $extensions -contains $_.Extension }).Count -gt 0 }
    $files = Get-ChildItem $folder -File | Where-Object { $extensions -contains $_.Extension } | Sort-Object Name

    $children = @()
    $children += $subfolders
    $children += $files

    for ($i = 0; $i -lt $children.Count; $i++) {
        $child = $children[$i]
        $childIsLast = ($i -eq $children.Count - 1)

        if ($child.PSIsContainer) {
            Show-ProjectTree $child.FullName ($level + 1) $childIsLast
        } else {
            $fileIndent = ""
            for ($j = 0; $j -lt $level; $j++) { $fileIndent += "│   " }
            $fileBranch = if ($childIsLast) { "└─ " } else { "├─ " }
            Write-Output "$fileIndent$fileBranch▫ $($child.Name)"

        }
    }
}

# ------------------------------------
# Legge percorso dal primo argomento
# ------------------------------------
$path = $args[0]
if (-not (Test-Path $path)) {
    Write-Host "Percorso non valido!"
    exit
}

$outputFile = Join-Path $path "ProjectTree.txt"
Show-ProjectTree $path | Out-File $outputFile -Encoding UTF8
Write-Host "Albero generato in: $outputFile"
