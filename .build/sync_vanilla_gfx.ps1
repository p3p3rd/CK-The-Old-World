# Configura los retratos vanilla y valida los recursos ya integrados en CKOW.
# Uso: powershell -NoProfile -ExecutionPolicy Bypass -File .build\sync_vanilla_gfx.ps1

$ErrorActionPreference = "Stop"
$root = "C:\Users\Francisco Aranda\Documents\GitHub\CK-The-Old-World"
$dst = $root

Push-Location $dst
try {
    # Regenerar las etnias vanilla para todas las culturas.
    & "powershell" -NoProfile -ExecutionPolicy Bypass -File (Join-Path $dst ".build\gen_ethnicities.ps1")

    # Desactivar cualquier arte low poly que siga activo.
    $renames = @(
        @("common\genes\zz_we_racial_genes.txt", "common\genes\zz_we_racial_genes.txt.disabled"),
        @("common\ethnicities\zz_we_racial_ethnicities.txt", "common\ethnicities\zz_we_racial_ethnicities.txt.disabled"),
        @("gfx\portraits\portrait_modifiers\zz_we_racial_appearance.txt", "gfx\portraits\portrait_modifiers\zz_we_racial_appearance.txt.disabled"),
        @("gfx\portraits\accessories\zz_we_low_poly.txt", "gfx\portraits\accessories\zz_we_low_poly.txt.disabled"),
        @("gfx\portraits\accessories\zz_we_low_poly_females.txt", "gfx\portraits\accessories\zz_we_low_poly_females.txt.disabled"),
        @("gfx\models\portraits\we_low_poly", "gfx\models\portraits\we_low_poly.disabled")
    )
    foreach ($r in $renames) {
        $from = Join-Path $dst $r[0]
        if (Test-Path $from) {
            Rename-Item -Path $from -NewName ((Split-Path $r[1] -Leaf))
            Write-Host "Desactivado: $($r[0])"
        }
    }

    # Confirmar que los recursos importados siguen presentes.
    $requiredResources = @(
        "common\men_at_arms_types\WH_regiment_types.txt",
        "gfx\coat_of_arms\textured_emblems",
        "gfx\interface\illustrations\men_at_arms_small",
        "localization\english\wh_redux_units_l_english.yml",
        "localization\english\wh_redux_holy_orders_l_english.yml"
    )
    foreach ($resource in $requiredResources) {
        if (-not (Test-Path (Join-Path $dst $resource))) {
            throw "Falta un recurso integrado necesario: $resource"
        }
    }
    Write-Host "Recursos integrados verificados."

    # Comprobar que no queden definiciones low poly activas.
    $lowPolyPaths = @(
        "common\genes\zz_we_racial_genes.txt",
        "common\ethnicities\zz_we_racial_ethnicities.txt",
        "gfx\portraits\portrait_modifiers\zz_we_racial_appearance.txt",
        "gfx\portraits\accessories\zz_we_low_poly.txt",
        "gfx\portraits\accessories\zz_we_low_poly_females.txt",
        "gfx\models\portraits\we_low_poly"
    )
    $activeLowPoly = @($lowPolyPaths | Where-Object { Test-Path (Join-Path $dst $_) })
    if ($activeLowPoly.Count -gt 0) {
        throw "Quedan recursos low poly activos: $($activeLowPoly -join ', ')"
    }
    Write-Host "No quedan recursos low poly activos."
}
finally {
    Pop-Location
}
