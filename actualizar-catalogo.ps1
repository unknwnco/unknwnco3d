$carpeta = Join-Path $PSScriptRoot 'dist\catalogo'
$imagenes = @{}
Get-ChildItem -LiteralPath $carpeta -File | Where-Object { $_.Extension -match '^\.(png|jpg|jpeg|webp|gif)$' } | Sort-Object Name | ForEach-Object { if (-not $imagenes.ContainsKey($_.BaseName.ToLowerInvariant())) { $imagenes[$_.BaseName.ToLowerInvariant()] = $_.Name } }
$elementos = @(Get-ChildItem -LiteralPath $carpeta -File | Where-Object { $_.Extension -match '^\.(stl|3mf)$' -and $imagenes.ContainsKey($_.BaseName.ToLowerInvariant()) } | Sort-Object Name | ForEach-Object { @{ nombre = $_.BaseName; stl = $_.Name; imagen = $imagenes[$_.BaseName.ToLowerInvariant()]; datos = [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName)) } })
$json = ConvertTo-Json -InputObject $elementos -Compress
Set-Content -LiteralPath (Join-Path $carpeta 'indice.js') -Value "window.catalogo3d = $json;" -Encoding utf8
Write-Host "Catálogo actualizado: $($elementos.Count) modelos."
