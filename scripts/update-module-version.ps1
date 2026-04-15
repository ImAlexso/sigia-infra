param (
    [string]$oldVersion = "v1.1.5",
    [string]$newVersion = "v1.1.6"
)

Write-Host "Updating module references from $oldVersion to $newVersion..."

Get-ChildItem -Path . -Recurse -Filter *.tf | ForEach-Object {
    (Get-Content $_.FullName) -replace "ref=$oldVersion", "ref=$newVersion" | Set-Content $_.FullName
}

Write-Host "Done."